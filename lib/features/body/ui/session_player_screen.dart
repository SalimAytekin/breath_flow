import 'dart:async';

import 'package:breathe_flow/evenly/access/free_tier.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../core/analytics/analytics_service.dart';
import '../../../core/storage/local_owner.dart';
import '../../../evenly/account/guest_mode.dart';
import '../../../evenly/intro/ev_intros.dart';
import '../domain/body_models.dart' show Equipment, Exercise;
import '../domain/journey_v2/engine.dart';
import '../domain/journey_v2/performance.dart' show ExerciseLog;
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
import '../application/first_workout.dart';
import '../application/workout_interruptions.dart';
import '../data/body_content.dart';
import '../domain/same_movement.dart';
import '../domain/session_builder.dart';
import 'body_labels.dart';
import 'session_coach_view.dart';
import 'session_pause.dart';
import 'session_player_view.dart';
import 'session_summary_screen.dart';
import 'set_entry.dart';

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

  /// Bu seansın önceki bölümünde ağrı bildirilen hareketler ("Baştan başla").
  final Set<String> reported;

  /// Kişi bu kadar süre görünmezse antrenman kendini duraklatır.
  static const lostGrace = Duration(seconds: 6);

  const SessionPlayerScreen({super.key, required this.session, this.coach = false, this.journey, this.lowEnergy = false, this.resume, this.reported = const {}});

  /// Bugün kartından devam: kamera koçu açılmaz (yeni kamera hakkı harcamasın).
  static Future<void> openResume(BuildContext context, ResumeRun run) async {
    final nav = Navigator.of(context);
    if (!await beforeStart(context, run.point.session)) return;
    nav.push(EvPageRoute(builder: (_) => SessionPlayerScreen(session: run.point.session, resume: run, lowEnergy: run.point.lowEnergy)));
  }

  /// Bu seansta kamera koçu kullanılabilir mi (Android'de en az bir hareket).
  static bool coachAvailable(BuiltSession s) =>
      !kIsWeb && s.items.any((it) => CoachLauncher.isAvailable(it.exercise));

  /// Her antrenman başlamadan önce: misafirin hakkı ([GuestMode]). false ise
  /// seans başlatılmaz. Ağrı bilgisi seans önizlemesindeki güvenlik satırındadır
  /// (ayrı tam ekran tanıtım yok); duraklatmadaki ağrı seçeneği aynen durur.
  static Future<bool> beforeStart(BuildContext context, BuiltSession s) async {
    if (!await GuestMode.mayStart(context, s)) return false;
    return context.mounted;
  }

  /// Kamera koçu varsayılandır: uygunsa izni ister; izin yoksa seans kamerasız açılır.
  /// Ücretsiz kamera hakkı yoksa seans yine başlar, kamerasız (kamerasız
  /// egzersiz hak gerektirmez); sıradaki ücretsiz hak bildirilir.
  static Future<bool> wantsCoach(BuildContext context, BuiltSession s) async {
    if (!coachAvailable(s)) return false;
    final access = context.read<CoachAccess>();
    if (!access.canStart(isPremium(context))) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text(coachNextFreeText(context, access.nextFreeAt))));
      return false;
    }
    // İlk kamera kullanımında kısa kurulum ve gizlilik (bir kez).
    await EvTabIntros.maybeShowCamera(context, s.items.map((it) => it.exercise).firstWhere(CoachLauncher.isAvailable));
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

  /// Kolay sürüm kişide olmayan bir aleti ya da istemediği bir duruşu
  /// gerektiriyorsa kütüphanenin uyarlama zinciri izlenir. Sandalye ve seansta
  /// zaten kullanılan alet var sayılır.
  Exercise? _fitEasier(Exercise e) {
    final ctx = context.read<BodyProfile>().buildContext();
    final r = SessionBuilder(_c.library).resolve(
      e,
      BuildContextData(preferences: ctx.preferences, equipment: {...ctx.equipment, Equipment.chair, ..._c.item.exercise.equipment}),
    );
    return r == null || r.level > _c.item.exercise.level ? null : r;
  }

  /// "Geçen sefer": bu seanstan önceki son gerçek sonuç (seans boyunca değişmez).
  ExerciseLog? _lastTime(Exercise e) => _last.putIfAbsent(e.id, () => _progress.lastResult(e.id));
  final Map<String, ExerciseLog?> _last = {};

  /// Motorun ağırlık tavsiyesi hareketten önce söylenir. Önerilen kilo belliyse
  /// (halter ya da evdeki dambıllar) "Bugün 12 kg ile dene" ('tryKg') denir; kişi
  /// başka ağırlık seçtiyse söylenmez.
  String? _loadAdvice(Exercise e) {
    final info = widget.journey?.infoFor(e.id);
    if (!const ['heavier', 'lighter'].contains(info?.loadAdvice)) return null;
    final changed = info!.loadKg != null && info.loadKg != _lastTime(e)?.loadKg;
    return !changed ? info.loadAdvice : (_c.load == info.loadKg ? 'tryKg' : null);
  }

  /// Bu seansın hareket kayıtları; [before] verilirse yalnız bitmiş hareketler.
  /// Yarım kalan ilk bölümün henüz geçmişe yazılmamış kayıtları da eklenir.
  List<ExerciseLog> _logs({int? before}) {
    final journey = widget.session.programId == BodyProgress.journeyId;
    return [
      ...?widget.resume?.point.logs,
      ...logsFromPlayer(
        _c,
        journey: widget.journey,
        index: journey ? (widget.session.sessionIndex ?? 0) - _progress.journeyFrom : 0,
        at: DateTime.now(),
        lowEnergy: widget.lowEnergy,
        offPlan: !journey,
        before: before,
      ),
    ];
  }

  bool _navigated = false;

  // Kapanırken (dispose) bağlam okunamaz; başta alınır.
  late final BodyProgress _progress;
  late final bool _guest;
  late final bool _isWorkout;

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
  Timer? _personLost;

  /// Duraklatma panelinde bir kez gösterilen neden (kişi kadrajdan çıktı).
  String? _pauseNote;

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
    LocalOwner.addOpen(_saveOpen);
    _progress = context.read<BodyProgress>();
    _guest = GuestMode.isGuest(context);
    _isWorkout = GuestMode.isWorkout(context, widget.session);
    final profile = context.read<BodyProfile>();
    _voice = EvenlyVoice(enabled: profile.voiceGuide);
    _c = SessionPlayerController(
      items: widget.resume?.items ?? widget.session.items,
      library: context.read<BodyContent>().exercises,
      onEvent: _onEvent,
      reported: widget.resume?.point.discomfortIds ?? widget.reported,
      fitEasier: _fitEasier,
    )
      ..lastTime = _lastTime
      ..suggestedLoad = ((e) => widget.journey?.infoFor(e.id)?.loadKg)
      ..loadAdvice = _loadAdvice
      ..addListener(_onChange);
    WakelockPlus.enable().catchError((_) {});
    _interruptions.start();
    if (widget.coach && SessionPlayerScreen.coachAvailable(widget.session)) _enableCoach();
    AnalyticsService.instance.logScreenView('workout');
    if (widget.resume == null && _isWorkout) FirstWorkout.started(_progress, guest: _guest);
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
    _watchPerson();
  }

  /// Çalışma sırasında kişi [lostGrace] boyunca kadrajda yoksa antrenman durur; uzaktaki kişi
  /// nedenini sesle duyar. Kısa kayıplarda yalnız sayım durur (motorun kendi davranışı);
  /// görünen kişinin açı/uzaklık sorunu da duraklatmaz, ekranda ve sesle söylenir.
  bool get _personGone {
    final out = _coach?.output;
    return _tracked &&
        _c.phase == PlayerPhase.work &&
        !_c.paused &&
        out?.state == CoachState.lost &&
        const {null, PositionIssue.notVisible, PositionIssue.lowVisibility}.contains(out?.issue);
  }

  void _watchPerson() {
    if (!_personGone) {
      _personLost?.cancel();
      _personLost = null;
      return;
    }
    _personLost ??= Timer(SessionPlayerScreen.lostGrace, () {
      _personLost = null;
      if (!mounted || !_personGone) return;
      _pauseNote = 'ev.player.lostPaused'.tr();
      _autoPause();
      if (_pauseOpen) {
        _voice.say('ev.player.lostPaused'.tr());
      } else {
        _pauseNote = null;
      }
    });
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
        final cue = c.setIndex == 0 && c.side == 0 ? styleCue(c.item.exercise, c.dosage.style) : null;
        final go = c.isReps ? 'ev.voice.goReps'.tr(args: ['${c.dosage.amount}']) : 'ev.voice.go'.tr();
        _voice.say(cue == null ? go : '$go $cue');
      case PlayerEvent.rep:
        _voice.say('${c.reps}');
      case PlayerEvent.targetMet:
        HapticFeedback.mediumImpact();
        _voice.say('ev.voice.targetMet'.tr(), interrupt: false);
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
      if (!_mine) return; // hesap değişti: kimsenin geçmişine yazılmaz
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
            exerciseLogs: _logs(),
            // Son setin ardından dinlenme yok: sonucu özetin başında düzeltilir.
            lastSetOf: _c.editable?.$1.exercise.id,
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

  /// Seans başladığında telefondaki kişi; hesap değişirse bu seans artık yazılmaz.
  final int _epoch = LocalOwner.epoch.value;
  bool get _mine => _epoch == LocalOwner.epoch.value;

  /// Hesap değişmeden hemen önce (bkz. [LocalOwner.saveOpen]).
  Future<void> _saveOpen() async => _navigated ? null : await _saveResume();

  /// Kalınan yeri cihaza yazar.
  Future<void> _saveResume() async {
    final p = _mine ? _resumePoint() : null;
    if (p != null) await ResumeStore.instance.save(p);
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
      discomfortIds: {..._c.reportedIds},
      lowEnergy: widget.lowEnergy,
      savedAt: DateTime.now(),
      recordAt: run?.point.recordAt,
      logs: [
        for (final l in _logs(before: _c.itemIndex))
          if (!l.discomfort) l,
      ],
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
    LocalOwner.removeOpen(_saveOpen);
    if (!_navigated && _mine) {
      _saveResume();
      if (_isWorkout) FirstWorkout.ended(_progress, full: false, seconds: _c.totalSeconds, guest: _guest);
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
    _personLost?.cancel();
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
    debugPrint('[PAUSE-DBG] setPaused($v) faz=${_c.phase.name} kalan=${_c.remaining}');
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

  /// Ağırlık penceresi: [done] az önceki setin, değilse sıradaki hareketin ağırlığı.
  /// Açıkken sayaç durur; o sırada uygulamadan çıkıldıysa antrenman kendiliğinden sürmez.
  Future<void> _openLoad({bool done = false}) async {
    if (_c.phase == PlayerPhase.done || _pauseOpen) return;
    final last = done ? _c.editable : null;
    final ex = last?.$1.exercise ?? _c.item.exercise;
    final owned = context.read<BodyProfile>().dumbbells ?? const <double>[];
    bool barbell(Exercise? e) => e?.equipment.contains(Equipment.barbell) ?? false;
    _pauseOpen = true;
    _setPaused(true);
    final kg = await showLoadSheet(
      context,
      exercise: ex,
      lang: _lang,
      current: last == null ? _c.load : last.$3.kg,
      recent: !barbell(ex) && owned.isNotEmpty ? owned : _progress.recentLoads(where: (id) => barbell(_c.library[id]) == barbell(ex)),
    );
    _pauseOpen = false;
    if (!mounted) return;
    if (kg != null) last == null ? _c.setLoad(kg) : _c.editLastSet(kg: kg);
    if (_recalibrate || _interruptions.inBackground) return _openPause();
    _setPaused(false);
  }

  Future<void> _openPause() async {
    if (_c.phase == PlayerPhase.done || _pauseOpen) return;
    debugPrint('[PAUSE-DBG] akış açıldı, sürüm=sonucsuz-kapanis-1');
    _pauseOpen = true;
    _setPaused(true);
    _voice.stop();
    var chosen = false;
    try {
      chosen = await _pauseFlow();
    } finally {
      _pauseOpen = false;
      _pauseNote = null;
    }
    if (!chosen || !mounted || _c.phase == PlayerPhase.done) return;
    // Seçim işlenirken arka plana geçildiyse antrenman sürmez.
    if (_interruptions.inBackground) return _openPause();
    _setPaused(false);
  }

  /// true: kullanıcı bir seçim yaptı, antrenman sürebilir. Sonuçsuz kapanan hiçbir pencere
  /// antrenmanı başlatmaz.
  Future<bool> _pauseFlow() async {
    while (true) {
      // Oynatıcının kendisi kapatılıyorsa yeni pencere açılmaz.
      if (!mounted || !(ModalRoute.of(context)?.isActive ?? true)) return false;
      final action = await showPausePanel(
        context,
        exercise: _c.item.exercise.name.of(_lang),
        detail: _setLine(_c),
        canEase: _c.easierOption != null,
        canSwap: _c.item.block == BlockKind.main && _alternatives(_c.item.exercise.id).isNotEmpty,
        endNote: _endNote(),
        note: _pauseNote,
      );
      debugPrint('[PAUSE-DBG] panel sonucu=$action mounted=$mounted');
      if (!mounted) return false;
      if (action != null && action != PauseAction.resume && action != PauseAction.pain) _log('workout_action', {'action': action.name});
      switch (action) {
        case PauseAction.easier:
          _c.makeEasier();
          _voice.say('ev.voice.getReady'.tr(args: [_c.item.exercise.name.of(_lang)]));
        case PauseAction.skipItem:
          _c.skipItem();
        case PauseAction.swap:
          // Seçim yapılmadan kapatıldı: duraklatmaya dönülür.
          if (!await _swapCurrent()) continue;
        case PauseAction.pain:
          // Seçim yapılmadan kapatıldı: antrenman başlamaz, duraklatmaya dönülür.
          if (!await _pain()) continue;
        case PauseAction.end:
          _c.finishNow();
        case PauseAction.resume:
          break;
        case null:
          continue;
      }
      return true;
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
    final all = journeyEngineV2(context).alternatives(journeyUserOf(context.read<BodyProfile>()), progress.journeyHistory(), s, progress.journeyIndex, id,
        today: Readiness(energy: widget.lowEnergy ? Energy.low : Energy.normal), afterDiscomfort: afterDiscomfort);
    // Bu seansta ağrı bildirilen hareket hiçbir listeden geri gelmez; ağrıda
    // bildirilmek üzere olan hareketin başka kimlikleri de önerilmez.
    return [
      for (final o in all)
        if (!_c.isReported(o.exercise) && !(afterDiscomfort && SameMovement.isIn(o.exercise, [id]))) o,
    ];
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
  /// false: seçim yapılmadan kapatıldı (geri tuşu, dışarı dokunma).
  Future<bool> _swapCurrent() async {
    final from = _c.item.exercise;
    final c = await showSwapSheet(
      context,
      from: from,
      options: _alternatives(from.id),
      currentDose: '${_c.item.sets} × ${dosageLabel(_c.dosage)}',
    );
    debugPrint('[PAUSE-DBG] değiştirme sonucu=${c == null ? 'null' : 'skip=${c.skip} reset=${c.reset} option=${c.option?.exercise.id}'} mounted=$mounted');
    if (!mounted) return true;
    if (c == null) return false;
    final progress = context.read<BodyProgress>();
    if (c.reset) {
      // Kalıcı tercihler silindi; bu hareket için bir seçim değil: duraklatmaya dönülür.
      await progress.setExercisePrefs(resetPrefs(DateTime.now()));
      return false;
    }
    if (c.skip) {
      _c.skipItem();
      return true;
    }
    final o = c.option!;
    if (c.scope != SwapScope.today) {
      await progress.setExercisePrefs(prefsAfterSwap(progress.exercisePrefs, from, o.exercise, c.scope, DateTime.now()));
    }
    _c.replaceCurrent(_itemOf(o));
    _voice.say('ev.voice.getReady'.tr(args: [o.exercise.name.of(_lang)]));
    return true;
  }

  /// Ağrı: hareket durur ve bu seansta geri gelmez. Ciddi belirtide seans güvenlik
  /// mesajıyla biter; değilse alternatif (varsa) seçilir ya da hareket bırakılır.
  /// false: ağrı bildirilmedi (kapatıldı ya da "sadece zorlandım"): duraklatmaya dönülür.
  Future<bool> _pain() async {
    final from = _c.item.exercise;
    final alt = _alternatives(from.id, afterDiscomfort: true).take(3).toList();
    final choice = await showPainPanel(context, alternatives: [for (final o in alt) (id: o.exercise.id, name: o.exercise.name.of(_lang))]);
    if (choice == null || !mounted) return false;
    switch (choice) {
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
            // Zemin ekranın kenarlarına kadar uzanır; güvenli alanı görünümler bırakır.
            builder: (context, _) => _body(context),
          ),
        ),
      ),
    );
  }

  Widget _body(BuildContext context) {
    final c = _c;
    if (c.items.isEmpty) return const SizedBox.shrink();
    final coach = _coach;
    if (coach != null) {
      return ListenableBuilder(
        listenable: coach,
        builder: (context, _) => SessionCoachView(
          player: c,
          coach: coach,
          tracked: _tracked,
          lang: _lang,
          voiceOn: _voice.enabled,
          onCameraCreated: () => _afterStart(coach, coach.start(front: _front)),
          onSwitchCamera: _switchCamera,
          onPause: _openPause,
          onVoice: _toggleVoice,
          onCoachOff: _toggleCoach,
          onLoad: _openLoad,
        ),
      );
    }

    return SessionPlayerView(
      player: c,
      lang: _lang,
      voiceOn: _voice.enabled,
      coachAvailable: SessionPlayerScreen.coachAvailable(widget.session),
      onPause: _openPause,
      onVoice: _toggleVoice,
      onCoach: _toggleCoach,
      onLoad: _openLoad,
      stepOf: _resumeStep,
    );
  }

  /// Devamda adım numarası asıl seanstan: ısınma adımları kalınan yeri gösterir.
  (int, int) Function(int)? get _resumeStep {
    final run = widget.resume;
    if (run == null) return null;
    return (i) => (run.sourceItem(i) + 1, run.point.items.length);
  }

  String _setLine(SessionPlayerController c) {
    final it = c.item;
    final parts = <String>[];
    if (it.sets > 1) parts.add('ev.player.setOf'.tr(args: ['${c.setIndex + 1}', '${it.sets}']));
    if (it.dosage.perSide) parts.add('ev.player.side'.tr(args: ['${c.side + 1}']));
    if (parts.isEmpty) parts.add(dosageLabel(it.dosage));
    return parts.join(' · ');
  }
}
