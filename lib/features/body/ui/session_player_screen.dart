import 'dart:async';

import 'package:breathe_flow/evenly/access/free_tier.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../core/analytics/analytics_service.dart';
import '../../../evenly/mind/breath_visual.dart';
import '../../../evenly/mind/mind_catalog.dart';
import '../../../evenly/intro/ev_intros.dart';
import '../domain/body_models.dart' show Exercise;
import '../domain/journey_v2/engine.dart';
import '../domain/journey_v2/readiness.dart';
import '../domain/journey_v2/swap.dart';
import '../application/journey_logs.dart';
import 'body_common.dart' show coachNextFreeText, isPremium, journeyEngineV2, journeyUserOf;
import 'journey_v2_widgets.dart';
import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../../coach/application/live_coach_controller.dart';
import '../../coach/engine/cue_manager.dart';
import '../../coach/engine/movement_analyzer.dart';
import '../../coach/engine/movement_spec.dart';
import '../../coach/engine/specs/specs.dart';
import '../../coach/platform/pose_stream.dart';
import '../../coach/ui/coach_launcher.dart';
import '../../coach/ui/live_coach_screen.dart';
import '../application/body_state.dart';
import '../application/evenly_voice.dart';
import '../application/session_player_controller.dart';
import '../application/session_resume.dart';
import '../application/workout_interruptions.dart';
import '../data/body_content.dart';
import '../domain/session_builder.dart';
import 'body_labels.dart';
import 'exercise_media.dart';
import 'session_coach_view.dart';
import 'session_pause.dart';
import 'session_summary_screen.dart';
import 'package:breathe_flow/utils/locale_case.dart';

class SessionPlayerScreen extends StatefulWidget {
  final BuiltSession session;

  /// Kamera koçuyla başla (izin önceden alınmış olmalı).
  final bool coach;

  /// V2 yolculuk seansı: hareket bilgisi, seans içi değiştirme ve ağrıda alternatif.
  final JourneySession? journey;

  /// Bugün düşük enerji seçildi (kayıtlar ilerlemeye sayılmaz).
  final bool lowEnergy;

  /// Yarım kalan seansa devam (bkz. [ResumeRun]): [session] asıl seanstır,
  /// oynatılan adımlar [resume]'dan gelir.
  final ResumeRun? resume;
  const SessionPlayerScreen({super.key, required this.session, this.coach = false, this.journey, this.lowEnergy = false, this.resume});

  /// Bugün kartından devam: kamera koçu açılmaz (yeni kamera hakkı harcamasın).
  static Future<void> openResume(BuildContext context, ResumeRun run) async {
    final nav = Navigator.of(context);
    await beforeStart(context);
    nav.push(EvPageRoute(builder: (_) => SessionPlayerScreen(session: run.point.session, resume: run, lowEnergy: run.point.lowEnergy)));
  }

  /// Bu seansta kamera koçu kullanılabilir mi (Android'de en az bir hareket).
  static bool coachAvailable(BuiltSession s) =>
      !kIsWeb && s.items.any((it) => CoachLauncher.isAvailable(it.exercise));

  /// Kamera koçu varsayılandır: uygunsa izni ister; izin yoksa seans kamerasız açılır.
  /// Ücretsiz kamera hakkı yoksa seans yine başlar, kamerasız (kamerasız
  /// egzersiz hak gerektirmez); sıradaki ücretsiz hak bildirilir.
  /// Her antrenman başlamadan önce: ilk kullanımda ağrı / rahatsızlık bilgisi (bir kez).
  static Future<void> beforeStart(BuildContext context) => EvTabIntros.maybeShowSafety(context);

  static Future<bool> wantsCoach(BuildContext context, BuiltSession s) async {
    if (!coachAvailable(s)) return false;
    final access = context.read<CoachAccess>();
    if (!access.canStart(isPremium(context))) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(coachNextFreeText(context, access.nextFreeAt))));
      return false;
    }
    // İlk kamera kullanımında kısa kurulum ve gizlilik (bir kez).
    await EvTabIntros.maybeShowCamera(context);
    if (!context.mounted) return false;
    // İzin reddinde seans kamerasız açılır (alternatif her zaman var).
    return ensureCameraPermission(context);
  }

  @override
  State<SessionPlayerScreen> createState() => _SessionPlayerScreenState();
}

class _SessionPlayerScreenState extends State<SessionPlayerScreen> {
  late final SessionPlayerController _c;
  late final EvenlyVoice _voice;
  String _lang = 'tr';
  bool _navigated = false;

  // ── kesinti ve duraklatma ──
  late final _interruptions = WorkoutInterruptions(onBackground: _onBackground, onForeground: _onForeground, onInterrupted: _onInterrupted);

  /// Duraklatma akışı (duraklatma, onay, ağrı, değiştirme) açık: ikincisi açılmaz.
  bool _pauseOpen = false;

  /// Kamera izni soruluyor: antrenman zaten duruyor, pencere üst üste binmez.
  bool _askingPermission = false;

  /// Kesintiden dönüldü: devamda kamera kişiyi yeniden görüp kalibre etmeden sayım yok.
  bool _recalibrate = false;

  /// Kesintiden önceki son kamera sonucu: yeni kare gelene dek "görüyor" sayılmaz.
  AnalyzerOutput? _stale;
  Timer? _cameraLost;

  // ── kamera koçu ──
  LiveCoachController? _coach;
  bool _front = true;
  String? _coachExId;
  CameraView? _lastView;
  int _repBase = 0;

  /// Koçun son tekrar saydığı an: süreli setlerde süre ancak hareket
  /// gerçekten yapılırken işler.
  DateTime? _lastRepAt;
  int _lastReps = 0;

  /// Bu seansın kamera oturum kimliği: ücretsiz hak seans başına bir kez,
  /// kamera kişiyi ilk kez takip ettiğinde harcanır (bkz. [CoachAccess]).
  final String _coachSessionId = newCoachSessionId();

  MovementSpec? _specFor(Exercise e) => CoachLauncher.isAvailable(e) ? CoachSpecs.byAnalyzerKey(e.camera.analyzerKey) : null;

  /// Şu anki hareket kamerayla izleniyor mu?
  bool get _tracked => _coach != null && _coachExId == _c.item.exercise.id;

  @override
  void initState() {
    super.initState();
    final profile = context.read<BodyProfile>();
    _voice = EvenlyVoice(enabled: profile.voiceGuide);
    _c = SessionPlayerController(
      items: widget.resume?.items ?? widget.session.items,
      library: context.read<BodyContent>().exercises,
      onEvent: _onEvent,
    )..addListener(_onChange);
    WakelockPlus.enable().catchError((_) {});
    _interruptions.start();
    if (widget.coach && SessionPlayerScreen.coachAvailable(widget.session)) _enableCoach();
    AnalyticsService.instance.logScreenView('workout');
    _log('workout_start', {'items': widget.session.items.length, if (widget.resume != null) 'resumed': 1});
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      _lang = evLang(context);
      await _voice.init(_lang);
      if (!mounted) return;
      if (!_c.paused) _voice.say('ev.voice.getReady'.tr(args: [_c.item.exercise.name.of(_lang)]));
      _c.start();
    });
  }

  void _enableCoach() {
    final first = widget.session.items.map((it) => _specFor(it.exercise)).whereType<MovementSpec>().first;
    _coach = LiveCoachController(spec: first, source: MethodChannelPoseSource(), onSpeak: _onCoachSpeak)..addListener(_onCoachChange);
    _c
      ..canStartWork = _coachSeesYou
      ..canCountWork = _coachInPosition;
    _coachExId = null;
    _lastView = null;
    _syncCoach(announce: false);
  }


  void _toggleVoice() {
    setState(() => _voice.enabled = !_voice.enabled);
    context.read<BodyProfile>().setVoice(_voice.enabled);
    if (!_voice.enabled) _voice.stop();
  }

  Future<void> _toggleCoach() async {
    if (_coach != null) {
      final old = _coach!;
      setState(() => _coach = null);
      _c.setCameraMode(false);
      _c
        ..canStartWork = null
        ..canCountWork = null;
      old.removeListener(_onCoachChange);
      old.dispose();
      _log('coach_toggle', {'on': 0});
      return;
    }
    final access = context.read<CoachAccess>();
    if (!access.canStart(isPremium(context), sessionId: _coachSessionId)) {
      _log('coach_limit_reached');
      // Egzersizin ortasında ödeme ekranı açılmaz; yalnız bilgi verilir.
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(coachNextFreeText(context, access.nextFreeAt))));
      return;
    }
    _setPaused(true);
    _askingPermission = true;
    final ok = await ensureCameraPermission(context);
    _askingPermission = false;
    if (!mounted) return;
    if (ok) {
      setState(_enableCoach);
      _log('coach_toggle', {'on': 1});
    }
    // İzin sorulurken uygulamadan çıkıldıysa (ayarlar, arama) kendiliğinden sürmez.
    if (_recalibrate) {
      await _openPause();
    } else {
      _setPaused(false);
    }
  }

  /// Kameradaki hareketi oynatıcının şu anki hareketiyle eşler. Hareket
  /// değişince analizör yeniden kurulur ve yeni pozisyon sesle söylenir.
  void _syncCoach({bool announce = true}) {
    final coach = _coach;
    if (coach == null) return;
    final ex = _c.item.exercise;
    final spec = _specFor(ex);
    _c.setCameraMode(spec != null);
    if (spec == null) {
      _coachExId = null;
      return;
    }
    if (_coachExId != ex.id) {
      coach.switchSpec(spec, targetHoldMs: _c.isReps ? null : _c.dosage.amount * 1000);
      _coachExId = ex.id;
      _repBase = 0;
      _lastReps = 0;
      _lastRepAt = null;
      if (announce && _lastView != spec.view) _voice.say('ev.view.${spec.view.name}'.tr(), interrupt: false);
      _lastView = spec.view;
    }
  }

  /// Koç kişiyi görüp kalibre oldu mu? Kamerasız harekette beklenmez.
  bool _coachSeesYou() => !_tracked || (_coach?.output?.state == CoachState.active && !identical(_coach?.output, _stale));

  /// Süreli sette süre işlesin mi: tutuşta pozisyondayken, kardiyoda hareket
  /// sürerken, diğerlerinde kişi takip edilirken.
  bool _coachInPosition() {
    if (!_tracked) return true;
    final out = _coach?.output;
    if (out == null || identical(out, _stale) || out.state != CoachState.active) return false;
    final sinceRep = _lastRepAt == null ? null : DateTime.now().difference(_lastRepAt!);
    return switch (_coach!.spec.pattern) {
      HoldPattern() => out.phase == 'holding',
      ActivityPattern() => out.phase == 'moving',
      // Tekrarlı desen ama süreli doz (ör. ayak bileği çevirme 30 sn): süre,
      // koç son birkaç saniyede bir tekrar saydıysa işler.
      AlternatingHoldPattern() => sinceRep != null && sinceRep < const Duration(seconds: 10),
      _ => sinceRep != null && sinceRep < const Duration(seconds: 6),
    };
  }

  void _onCoachSpeak(Cue cue) {
    // Tekrar sayısını oynatıcı söyler; koç çalışma sırasında, başlamayı
    // beklerken de yalnız konum ipuçlarını söyler.
    final waiting = _c.waitingForCoach && cue.kind == CueKind.positioning;
    if (!_tracked || (_c.phase != PlayerPhase.work && !waiting) || cue.kind == CueKind.rep || !_voice.enabled) return;
    _voice.say(cueText(cue), interrupt: cue.kind == CueKind.safety);
  }

  void _onCoachChange() {
    _watchCamera();
    final out = _coach?.output;
    if (out == null || !_tracked) return;
    // Kamera gerçekten kullanıldı (ilk sayılan tekrar ya da yeterli tutuş):
    // bu seansın hakkı bir kez harcanır. Kalibrasyon ya da yalnız görünmek saymaz.
    if (out.state == CoachState.active && FreeTier.coachUseQualifies(reps: out.reps, heldMs: out.heldMs, doneSides: out.doneSides.length)) {
      final access = context.read<CoachAccess>();
      if (!access.claimed(_coachSessionId)) access.claim(_coachSessionId, isPremium: isPremium(context));
    }
    if (out.reps > _lastReps) _lastRepAt = DateTime.now();
    _lastReps = out.reps;
    _c.setCameraReps(out.reps - _repBase);
  }

  /// Arka plan: kalınan yer yazılır, antrenman durur, kamera serbest bırakılır.
  void _onBackground() {
    _saveResume();
    _autoPause();
    _coach?.suspend();
  }

  /// Dönüş: kamera yeniden açılır ama antrenman, kullanıcı "Devam et" diyene dek durur.
  void _onForeground() {
    final coach = _coach;
    if (coach != null && coach.suspended) _afterStart(coach, coach.resumeFromBackground(front: _front));
  }

  /// Uygulama önde kesildi (iOS). İzin penceresi de böyle görünür; antrenman orada zaten durur.
  void _onInterrupted() {
    if (!_askingPermission) _autoPause();
  }

  /// Kesinti: antrenmanı durdurur ve duraklatma pencerelerinden biri açık değilse açar.
  /// Açıksa (ağrı dahil) olduğu gibi bırakır.
  void _autoPause() {
    if (_c.phase == PlayerPhase.done) return;
    _recalibrate = true;
    _setPaused(true);
    _voice.stop();
    if (!_pauseOpen && !_askingPermission) _openPause();
  }

  /// Kamera açılırken uygulama arka plana geçmiş olabilir: açılınca yine bırakılır.
  Future<void> _afterStart(LiveCoachController coach, Future<void> started) async {
    await started;
    if (mounted && identical(coach, _coach) && _interruptions.inBackground) await coach.suspend();
  }

  /// Sistem kamerayı kesti (iOS: görüntülü arama, çoklu görev). Anlık hatalar
  /// kendiliğinden toparlandığı için kısa süre beklenir.
  void _watchCamera() {
    if (_coach?.cameraInterrupted ?? false) {
      _cameraLost ??= Timer(const Duration(seconds: 1), () {
        if (mounted && (_coach?.cameraInterrupted ?? false)) _autoPause();
      });
    } else {
      _cameraLost?.cancel();
      _cameraLost = null;
    }
  }

  Future<void> _switchCamera() async {
    final coach = _coach;
    if (coach == null) return;
    _front = !_front;
    await coach.source.stop();
    coach.phase = LiveCoachPhase.idle;
    await _afterStart(coach, coach.start(front: _front));
  }

  void _onEvent(PlayerEvent e, SessionPlayerController c) {
    // Güvenlik durdurması: ne "sıradaki hareket" ne de "harika iş" söylenir.
    if (_stoppedForSafety) return;
    final name = c.item.exercise.name.of(_lang);
    if (e == PlayerEvent.restStarted || e == PlayerEvent.sideSwitch || e == PlayerEvent.workStarted) _syncCoach();
    switch (e) {
      case PlayerEvent.workStarted:
        HapticFeedback.mediumImpact();
        _repBase = _coach?.output?.reps ?? 0;
        _voice.say(c.isReps ? 'ev.voice.goReps'.tr(args: ['${c.dosage.amount}']) : 'ev.voice.go'.tr());
      case PlayerEvent.rep:
        _voice.say('${c.reps}');
      case PlayerEvent.countdown:
        if (c.remaining <= 3) _voice.say('${c.remaining}');
      case PlayerEvent.sideSwitch:
        HapticFeedback.lightImpact();
        _voice.say('ev.voice.switchSide'.tr());
      case PlayerEvent.restStarted:
        HapticFeedback.lightImpact();
        _voice.say(c.setIndex > 0 ? 'ev.voice.restSet'.tr() : 'ev.voice.restNext'.tr(args: [name]));
      case PlayerEvent.finished:
        HapticFeedback.heavyImpact();
        _voice.say('ev.voice.done'.tr());
    }
  }

  void _onChange() {
    if (_c.phase == PlayerPhase.done && !_navigated) {
      _navigated = true;
      final run = widget.resume;
      final sessionDone = run == null ? _c.completedItems : run.point.completedItems + run.completedOfSession(_c);
      final full = !_stoppedForSafety && sessionDone >= widget.session.items.length;
      // Tamamlandı ya da güvenlik nedeniyle durdu: devam yok. Erken bitirildiyse
      // kalınan yer saklanır (devam bugün teklif edilir).
      if (full || _stoppedForSafety) {
        ResumeStore.instance.clear(key: _resumeKey);
      } else {
        _saveResume();
      }
      _log('workout_complete', {
        'duration_s': _c.totalSeconds,
        'work_s': _c.workSeconds,
        'completed': _c.completedItems,
        'skipped': _c.skippedItems,
        'items': _c.items.length,
        'easier': _c.easierSwaps,
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        Navigator.of(context).pushReplacement(EvPageRoute(
          builder: (_) => SessionSummaryScreen(
            session: widget.session,
            seconds: (run?.point.seconds ?? 0) + _c.totalSeconds,
            workSeconds: (run?.point.workSeconds ?? 0) + _c.workSeconds,
            completedItems: sessionDone,
            easierSwaps: (run?.point.easierSwaps ?? 0) + _c.easierSwaps,
            resumeKey: _resumeKey,
            mergeWith: run?.point.recordAt,
            journey: widget.journey,
            exerciseLogs: widget.session.programId == BodyProgress.journeyId
                ? logsFromPlayer(_c,
                    journey: widget.journey,
                    index: (widget.session.sessionIndex ?? 0) - context.read<BodyProgress>().journeyFrom,
                    at: DateTime.now(),
                    lowEnergy: widget.lowEnergy)
                : const [],
            stoppedForSafety: _stoppedForSafety,
          ),
        ));
      });
    }
  }

  /// Antrenman olayı: seans türü ve koç durumu her olaya eklenir. Ağrı ve
  /// güvenlik durdurmaları Analytics'e gönderilmez.
  void _log(String name, [Map<String, Object?> params = const {}]) {
    final pid = widget.session.programId;
    AnalyticsService.instance.logEvent(name, {
      'kind': pid == BodyProgress.journeyId ? 'journey' : (pid ?? 'quick'),
      'coach_on': _coach != null ? 1 : 0,
      ...params,
    });
  }

  String get _resumeKey => widget.resume?.point.key ?? ResumePoint.keyOf(widget.session);

  /// Kalınan yeri cihaza yazar.
  void _saveResume() {
    final p = _resumePoint();
    if (p != null) ResumeStore.instance.save(p);
  }

  /// Şu an bırakılırsa saklanacak nokta (tek hareket denemeleri ve kısa molalar için null).
  ResumePoint? _resumePoint() {
    if (_stoppedForSafety || widget.session.items.length < ResumePoint.minItems || _c.items.isEmpty) return null;
    final run = widget.resume;
    final idx = run == null ? _c.itemIndex : run.sourceItem(_c.itemIndex);
    // Devamda başa eklenen ısınma asıl seansa sayılmaz.
    final items = run == null ? List<BuiltItem>.of(_c.items) : _mergedItems(run);
    if (idx >= items.length) return null;
    return ResumePoint(
      key: _resumeKey,
      programId: widget.session.programId,
      sessionIndex: widget.session.sessionIndex,
      title: widget.session.title,
      items: items,
      itemIndex: idx,
      seconds: (run?.point.seconds ?? 0) + _c.totalSeconds,
      workSeconds: (run?.point.workSeconds ?? 0) + _c.workSeconds,
      completedItems: run == null ? _c.completedItems : run.point.completedItems + run.completedOfSession(_c),
      easierSwaps: (run?.point.easierSwaps ?? 0) + _c.easierSwaps,
      discomfortIds: {...?run?.point.discomfortIds, for (final d in _c.stoppedForDiscomfort) d.$1.exercise.id},
      lowEnergy: widget.lowEnergy,
      savedAt: DateTime.now(),
      recordAt: run?.point.recordAt,
    );
  }

  /// Devam oturumundaki değişiklikler (kolaylaştırma, değiştirme) asıl listeye yansır.
  List<BuiltItem> _mergedItems(ResumeRun run) {
    final out = List<BuiltItem>.of(run.point.items);
    for (var i = run.prefix; i < _c.items.length; i++) {
      final s = run.sourceIndex[i];
      if (s >= 0 && s < out.length) out[s] = _c.items[i];
    }
    return out;
  }

  @override
  void dispose() {
    if (!_navigated) {
      _saveResume();
      // Seans bitmeden çıkıldı (geri tuşu ya da "bitir" değil).
      _log('workout_exit', {
        'at_item': _c.itemIndex,
        'items': _c.items.length,
        'duration_s': _c.totalSeconds,
        'completed': _c.completedItems,
      });
    }
    _interruptions.dispose();
    _cameraLost?.cancel();
    _coach?.removeListener(_onCoachChange);
    _coach?.dispose();
    _c.removeListener(_onChange);
    _c.dispose();
    _voice.stop();
    WakelockPlus.disable().catchError((_) {});
    super.dispose();
  }

  /// Oynatıcı ve kamera koçu birlikte durur: duraklatmada görülen hareket ne
  /// sayılır ne de devamda eklenir, koç konuşmaz. (Kamera açık kalır.)
  void _setPaused(bool v) {
    final coach = _coach;
    if (coach != null && coach.paused != v) coach.togglePause();
    if (!v && _recalibrate) {
      _recalibrate = false;
      if (coach != null) {
        // Sayılmış tekrarlar kalır; eski kare "pozisyonda" sayılmaz.
        coach.recalibrate();
        _stale = coach.output;
      }
    }
    _c.setPaused(v);
  }

  /// Onayda gösterilen açıklama: şu an bitirilirse gerçekten ne kaydedilir.
  String _endNote() {
    final work = (widget.resume?.point.workSeconds ?? 0) + _c.workSeconds;
    final point = _resumePoint();
    return [
      (work >= SessionSummaryScreen.minRecordSeconds ? 'ev.player.endSaved' : 'ev.player.endShort').tr(),
      if (point != null && ResumeRun.build(point, DateTime.now()) != null) 'ev.player.endKept'.tr(),
    ].join(' ');
  }

  Future<void> _openPause() async {
    if (_c.phase == PlayerPhase.done || _pauseOpen) return;
    _pauseOpen = true;
    _setPaused(true);
    _voice.stop();
    try {
      await _pauseFlow();
    } finally {
      _pauseOpen = false;
    }
    if (!mounted || _c.phase == PlayerPhase.done) return;
    // Seçim işlenirken arka plana geçildiyse antrenman sürmez.
    if (_interruptions.inBackground) return _openPause();
    _setPaused(false);
  }

  Future<void> _pauseFlow() async {
    while (true) {
      if (!mounted) return;
      final action = await showPausePanel(
        context,
        exercise: _c.item.exercise.name.of(_lang),
        detail: _setLine(_c),
        easier: _c.easierOption?.name.of(_lang),
        canSwap: widget.journey != null && _c.item.block == BlockKind.main,
        endNote: _endNote(),
      );
      if (!mounted) return;
      if (action != null && action != PauseAction.resume && action != PauseAction.pain) _log('workout_action', {'action': action.name});
      switch (action) {
        case PauseAction.easier:
          _c.makeEasier();
          _voice.say('ev.voice.getReady'.tr(args: [_c.item.exercise.name.of(_lang)]));
        case PauseAction.skipItem:
          _c.skipItem();
        case PauseAction.swap:
          await _swapCurrent();
        case PauseAction.pain:
          // Seçim yapılmadan kapatıldı: antrenman başlamaz, duraklatmaya dönülür.
          if (!await _pain()) continue;
        case PauseAction.end:
          _c.finishNow();
        case PauseAction.resume || null:
          break;
      }
      break;
    }
  }

  bool _stoppedForSafety = false;

  List<SwapOption> _alternatives(String id, {bool afterDiscomfort = false}) {
    final js = widget.journey;
    if (js == null) return const [];
    final progress = context.read<BodyProgress>();
    final s = JourneySession(
      built: BuiltSession(title: js.title, items: _c.items, programId: js.built.programId, sessionIndex: js.built.sessionIndex),
      week: js.week,
      day: js.day,
      title: js.title,
      info: js.info,
      deload: js.deload,
    );
    return journeyEngineV2(context).alternatives(journeyUserOf(context.read<BodyProfile>()), progress.journeyHistory(), s, progress.journeyIndex, id,
        today: Readiness(energy: widget.lowEnergy ? Energy.low : Energy.normal), afterDiscomfort: afterDiscomfort);
  }

  BuiltItem _itemOf(SwapOption o) {
    // Orijinal harekete geri dönülürse "yerine" notu kalkar.
    final from = _c.item.adaptedFrom ?? _c.item.exercise;
    return BuiltItem(
        exercise: o.exercise,
        block: _c.item.block,
        sets: o.dose.sets,
        dosage: o.dose.dosageOf(o.exercise),
        restSeconds: o.dose.rest,
        adaptedFrom: from.id == o.exercise.id ? null : from);
  }

  /// Seans içi değiştirme (önizlemedeki sayfanın aynısı).
  Future<void> _swapCurrent() async {
    final from = _c.item.exercise;
    final c = await showSwapSheet(context, from: from, options: _alternatives(from.id));
    if (c == null || !mounted) return;
    final progress = context.read<BodyProgress>();
    if (c.reset) {
      await progress.setExercisePrefs(resetPrefs(DateTime.now()));
      return;
    }
    if (c.skip) {
      _c.skipItem();
      return;
    }
    final o = c.option!;
    if (c.scope != SwapScope.today) {
      await progress.setExercisePrefs(prefsAfterSwap(progress.exercisePrefs, from, o.exercise, c.scope, DateTime.now()));
    }
    _c.replaceCurrent(_itemOf(o));
    _voice.say('ev.voice.getReady'.tr(args: [o.exercise.name.of(_lang)]));
  }

  /// Ağrı/rahatsızlık: hareket durur. Ciddi belirtide seans güvenlik mesajıyla biter;
  /// olağan zorlanmada ağrısız bir alternatif (varsa) önerilir, yoksa hareket çıkarılır.
  /// false: seçim yapılmadan kapatıldı.
  Future<bool> _pain() async {
    final from = _c.item.exercise;
    final alt = _alternatives(from.id, afterDiscomfort: true).take(3).toList();
    final choice = await showPainPanel(context, alternatives: [for (final o in alt) (id: o.exercise.id, name: o.exercise.name.of(_lang))]);
    if (choice == null || !mounted) return false;
    switch (choice) {
      case 'resume':
        break;
      case 'severe':
        // Önce işaretlenir: son harekette rahatsızlık kaydı seansı hemen bitirir.
        _stoppedForSafety = true;
        _voice.stop();
        _c.reportDiscomfort();
        _c.finishNow();
      case 'remove':
        _c.reportDiscomfort();
      default:
        final o = alt.firstWhere((x) => 'alt:${x.exercise.id}' == choice);
        _c.reportDiscomfort(replacement: _itemOf(o));
        _voice.say('ev.voice.getReady'.tr(args: [o.exercise.name.of(_lang)]));
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: EvenlyTheme.dark,
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _openPause();
        },
        child: Scaffold(
          backgroundColor: EvenlyColors.background,
          body: ListenableBuilder(
            listenable: _c,
            builder: (context, _) => SafeArea(child: _body(context)),
          ),
        ),
      ),
    );
  }

  Widget _body(BuildContext context) {
    final c = _c;
    if (c.items.isEmpty) return const SizedBox.shrink();
    final it = c.item;
    final ex = it.exercise;
    final isWork = c.phase == PlayerPhase.work;
    final isRest = c.phase == PlayerPhase.rest;
    final accent = ex.isBreathing ? EvenlyColors.breath : EvenlyColors.move;
    final h = MediaQuery.of(context).size.height;

    final topBar = Padding(
          padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
          child: Row(
            children: [
              IconButton(
                tooltip: 'ev.player.pause'.tr(),
                onPressed: _openPause,
                icon: const Icon(Icons.close_rounded, color: EvenlyColors.text),
              ),
              Expanded(
                child: Row(
                  children: [
                    for (var i = 0; i < c.items.length; i++)
                      Expanded(
                        child: Container(
                          height: 4,
                          margin: const EdgeInsets.symmetric(horizontal: 1.5),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(2),
                            color: i < c.itemIndex
                                ? accent
                                : i == c.itemIndex
                                    ? accent.withValues(alpha: 0.5)
                                    : EvenlyColors.surfaceHigh,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'ev.player.voice'.tr(),
                onPressed: _toggleVoice,
                icon: Icon(_voice.enabled ? Icons.volume_up_rounded : Icons.volume_off_rounded, color: EvenlyColors.textBody),
              ),
              if (SessionPlayerScreen.coachAvailable(widget.session))
                IconButton(
                  tooltip: 'ev.player.coachToggle'.tr(),
                  onPressed: _toggleCoach,
                  icon: Icon(_coach != null ? Icons.videocam_rounded : Icons.videocam_off_rounded,
                      color: _coach != null ? EvenlyColors.coach : EvenlyColors.textBody),
                ),
            ],
          ),
        );

    final controls = Padding(
      padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 0, EvenlySpace.page, 16),
      child: Row(
        children: [
          if (isRest && !c.restIsSideSwitch) ...[
            Expanded(child: EvButton('ev.player.plus15'.tr(), kind: EvButtonKind.secondary, onPressed: () => c.addRest(15))),
            const SizedBox(width: 10),
          ],
          _RoundButton(icon: Icons.pause_rounded, onTap: _openPause, label: 'ev.player.pause'.tr()),
          const SizedBox(width: 10),
          Expanded(
            flex: 2,
            child: EvButton(
              isWork ? (c.isReps ? 'ev.player.doneSet'.tr() : 'ev.player.skip'.tr()) : 'ev.player.startNow'.tr(),
              icon: isWork ? Icons.check_rounded : Icons.play_arrow_rounded,
              onPressed: c.skip,
            ),
          ),
        ],
      ),
    );

    final coach = _coach;
    if (coach != null) {
      // Kamera koçu: AI Koç'un canlı ekran tasarımı, tam ekran.
      return ListenableBuilder(
        listenable: coach,
        builder: (context, _) => SessionCoachView(
          player: c,
          coach: coach,
          tracked: _tracked,
          lang: _lang,
          voiceOn: _voice.enabled,
          breath: ex.isBreathing && MindCatalog.forBodyExercise(ex.id) != null ? _breathOrb(c, ex, 240) : null,
          onCameraCreated: () => _afterStart(coach, coach.start(front: _front)),
          onSwitchCamera: _switchCamera,
          onPause: _openPause,
          onVoice: _toggleVoice,
          onCoachOff: _toggleCoach,
        ),
      );
    }

    return Column(
      children: [
        topBar,
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 8, EvenlySpace.page, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  isRest
                      ? (c.restIsSideSwitch ? 'ev.player.switchSide'.tr() : 'ev.player.rest'.tr()).upperIn(context)
                      : isWork
                          ? 'ev.block.${it.block.name}'.tr().upperIn(context)
                          : 'ev.player.getReady'.tr().upperIn(context),
                  style: EvenlyText.overline.copyWith(color: isRest ? EvenlyColors.breath : accent),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                if (isRest && !c.restIsSideSwitch)
                  Text('ev.player.next'.tr(), style: EvenlyText.caption, textAlign: TextAlign.center),
                Text(ex.name.of(_lang), style: EvenlyText.title, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 6),
                Text(_setLine(c), style: EvenlyText.caption, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                if (ex.isBreathing && MindCatalog.forBodyExercise(ex.id) != null)
                  Center(child: _breathOrb(c, ex, (h * (isWork ? 0.36 : 0.24)).clamp(160.0, 320.0)))
                else
                  ExerciseMedia(exercise: ex, height: (h * (isWork ? 0.30 : 0.22)).clamp(140.0, 300.0), animate: true),
                const SizedBox(height: 18),
                _counter(c, accent),
                const SizedBox(height: 10),
                if (isWork)
                  Text(ex.cue.of(_lang), style: EvenlyText.body.copyWith(color: EvenlyColors.text), textAlign: TextAlign.center)
                else if (isRest && !c.restIsSideSwitch)
                  Text(dosageLabel(it.dosage) + (it.sets > 1 ? ' · ${'ev.player.setOf'.tr(args: ['${c.setIndex + 1}', '${it.sets}'])}' : ''),
                      style: EvenlyText.caption, textAlign: TextAlign.center),
                if (it.adaptedFrom != null) ...[
                  const SizedBox(height: 8),
                  Text('ev.plan.adaptedFrom'.tr(args: [it.adaptedFrom!.name.of(_lang)]),
                      style: EvenlyText.small, textAlign: TextAlign.center),
                ],
              ],
            ),
          ),
        ),
        controls,
      ],
    );
  }

  /// Nefes hareketi Mind'daki egzersizin ritmiyle ve Mind'ın nefes görseliyle oynar.
  Widget _breathOrb(SessionPlayerController c, Exercise ex, double size) {
    final steps = MindCatalog.forBodyExercise(ex.id)!.steps;
    final at = c.phase == PlayerPhase.work ? breathStepAt(steps, c.workElapsed) : null;
    return BreathOrb(
      size: size,
      phase: at?.step.type,
      phaseSeconds: at?.step.duration ?? 0,
      phaseKey: at == null ? null : (c.itemIndex, c.setIndex, at.cycle, at.index),
      running: !c.paused && at != null,
      label: at == null ? 'ev.mind.getReady'.tr() : MindCatalog.phaseLabel(at.step.type),
      value: at == null ? '${c.remaining.clamp(0, 99)}' : '${at.step.duration - at.intoStep}',
    );
  }

  String _setLine(SessionPlayerController c) {
    final it = c.item;
    final parts = <String>[];
    if (it.sets > 1) parts.add('ev.player.setOf'.tr(args: ['${c.setIndex + 1}', '${it.sets}']));
    if (it.dosage.perSide) parts.add('ev.player.side'.tr(args: ['${c.side + 1}']));
    if (parts.isEmpty) parts.add(dosageLabel(it.dosage));
    return parts.join(' · ');
  }

  Widget _counter(SessionPlayerController c, Color accent) {
    final isWork = c.phase == PlayerPhase.work;
    if (isWork && c.isReps) {
      return Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('${c.reps}', style: EvenlyText.counter.copyWith(color: accent)),
              Text(' / ${c.dosage.amount}', style: EvenlyText.title.copyWith(color: EvenlyColors.textMuted)),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(c.cameraReps ? Icons.videocam_rounded : Icons.speed_rounded, size: 14, color: c.cameraReps ? EvenlyColors.coach : EvenlyColors.textFaint),
              const SizedBox(width: 4),
              Flexible(
                  child: Text(c.cameraReps ? 'ev.player.coachCounting'.tr() : 'ev.player.tempoNote'.tr(args: ['${c.dosage.secondsPerRep}']),
                      style: EvenlyText.small)),
            ],
          ),
          const SizedBox(height: 10),
          EvProgressBar(c.workProgress, color: accent),
        ],
      );
    }
    final color = c.phase == PlayerPhase.rest ? EvenlyColors.breath : accent;
    return Column(
      children: [
        Text(_fmt(c.remaining), style: EvenlyText.counter.copyWith(color: color), textAlign: TextAlign.center),
        if (isWork) ...[const SizedBox(height: 10), EvProgressBar(c.workProgress, color: accent)],
      ],
    );
  }

  String _fmt(int s) {
    if (s < 60) return '$s';
    final m = s ~/ 60;
    final r = s % 60;
    return '$m:${r.toString().padLeft(2, '0')}';
  }
}

class _RoundButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String label;
  const _RoundButton({required this.icon, required this.onTap, required this.label});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: EvenlyColors.surfaceHigh,
        shape: const CircleBorder(side: BorderSide(color: EvenlyColors.line)),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: const SizedBox(width: 56, height: 56, child: Icon(Icons.pause_rounded, color: EvenlyColors.text)),
        ),
      ),
    );
  }
}
