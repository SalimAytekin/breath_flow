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
import '../../../evenly/access/body_v2_access.dart';
import '../../../evenly/account/guest_mode.dart';
import '../../../evenly/intro/ev_intros.dart';
import '../domain/body_models.dart' show DosageType, Equipment, Exercise, Experience, Program, RepStyle;
import '../domain/exercise_goal.dart';
import '../domain/home_weights.dart';
import '../domain/journey_v2/engine.dart';
import '../domain/journey_v2/performance.dart' show ExerciseLog;
import '../domain/journey_v2/readiness.dart';
import '../domain/journey_v2/swap.dart';
import '../application/journey_logs.dart';
import 'body_common.dart' show coachNextFreeText, isPremium, journeyEngineV2, journeyUserOf;
import 'journey_v2_widgets.dart';
import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../../coach/application/coach_dev.dart';
import '../../coach/application/coach_speech.dart';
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
import '../domain/session_maker.dart';
import '../domain/set_tracking.dart';
import '../domain/strength.dart';
import 'body_labels.dart';
import 'how_to.dart';
import 'load_sheet.dart';
import 'make_session_data.dart' show makerFor;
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

  /// Seans kurucuyla hazırlandıysa seçimi: değiştirme, kolaylaştırma ve ağırlık önerisi ona uyar.
  final MakeRequest? made;

  /// Seanslarım'dan başlatılan seansın seçimi: yalnız değiştirme ve kolaylaştırma ona uyar; seans
  /// yine kişinin kendi seansıdır (hak, kayıt ve ağırlık önerisi değişmez).
  final MakeRequest? rules;

  /// Bugün düşük enerji seçildi (kayıtlar ilerlemeye sayılmaz).
  final bool lowEnergy;

  /// Yarım kalan seansa devam (bkz. [ResumeRun]): [session] asıl seanstır,
  /// oynatılan adımlar [resume]'dan gelir.
  final ResumeRun? resume;

  /// Bu seansın önceki bölümünde ağrı bildirilen hareketler ("Baştan başla").
  final Set<String> reported;

  /// Kişi bu kadar süre görünmezse antrenman kendini duraklatır.
  static const lostGrace = Duration(seconds: 6);

  /// Koç takılırsa (sn): kamera bu kadar açılmazsa kamerasız, kişi görüldüğü hâlde set
  /// bu kadar ilerlemezse tempoyla sürülür; hiç kimse gelmezse antrenman durur.
  static const cameraGrace = 10, countGrace = 20, absentGrace = 60;

  /// Testte konuşma sırasının saati (ms).
  @visibleForTesting
  static int Function()? debugNow;

  const SessionPlayerScreen({
    super.key,
    required this.session,
    this.coach = false,
    this.journey,
    this.made,
    this.rules,
    this.lowEnergy = false,
    this.resume,
    this.reported = const {},
  });

  /// Bugün kartından devam: kamera koçu açılmaz (yeni kamera hakkı harcamasın).
  static Future<void> openResume(BuildContext context, ResumeRun run) async {
    final nav = Navigator.of(context);
    if (!await beforeStart(context, run.point.session)) return;
    nav.push(EvPageRoute(builder: (_) => SessionPlayerScreen(session: run.point.session, made: run.point.made, rules: run.point.rules, resume: run, lowEnergy: run.point.lowEnergy)));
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

  /// Kişi son antrenmanında kamerayı mı seçti. Hiç seçmediyse antrenman kamerasız başlar (K-69);
  /// seçim sorulmadan önce kamerayı kullanmış olan kameralı sürer.
  static bool prefersCamera(BodyProfile profile, BodyProgress progress) => profile.camera ?? progress.history.any((r) => r.camera);

  /// Kamerayı seçen kişide: uygunsa izni ister; izin yoksa seans kamerasız açılır.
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
    if (_swaps case final m?) {
      // Araç tercihi ana bölümde aranır; tercihin dışında elle eklenmiş harekette aranmaz.
      final main = _c.item.block == BlockKind.main && m.onTool(_c.item.exercise);
      final to = (main ? m.fitsMain(e) : m.fits(e)) ? e : m.easierOf(e, main: main);
      return to == null || to.level > _c.item.exercise.level ? null : to;
    }
    final ctx = context.read<BodyProfile>().buildContext();
    final r = SessionBuilder(_c.library).resolve(
      e,
      BuildContextData(preferences: ctx.preferences, equipment: {...ctx.equipment, Equipment.chair, ..._c.item.exercise.equipment}, noTowel: ctx.noTowel),
    );
    return r == null || r.level > _c.item.exercise.level ? null : r;
  }

  /// "Geçen sefer": bu seanstan önceki son gerçek sonuç (seans boyunca değişmez).
  ExerciseLog? _lastTime(Exercise e) => _last.putIfAbsent(e.id, () => _progress.lastResult(e.id));
  final Map<String, ExerciseLog?> _last = {};

  /// Setin yarıştığı sayılar; seans boyunca değişmez.
  SetRace? _race(BuiltItem it, int set, {required bool loaded, int? dumbbells}) => _races.putIfAbsent(
    (it.exercise.id, it.dosage.style, it.dosage.type, loaded, dumbbells, set),
    () => SetRace.of(
      _progress.exerciseLog,
      it.exercise.id,
      set: set,
      style: it.dosage.style,
      timed: it.dosage.type == DosageType.time,
      loaded: loaded,
      dumbbells: dumbbells,
    ),
  );
  final Map<(String, RepStyle, DosageType, bool, int?, int), SetRace?> _races = {};

  /// Önizlemede seçilen ağırlık; yarım seansa devamda ilk bölümde kullanılan (hangisi yeniyse).
  PlannedLoad? _plannedLoad(Exercise e) {
    final plan = _profile.plannedLoads[e.id], point = widget.resume?.point, start = _profile.startLoads[e.id];
    final log = [...?point?.logs, if (point?.open case final o?) o].where((l) => l.exerciseId == e.id && l.loadKg != null).lastOrNull;
    // İlk bölümde kilo sorusu cevaplandıysa sıradaki kiloyu o cevap belirler.
    if (log == null || (plan != null && plan.at.isAfter(log.at)) || (start?.holds(log) ?? false)) return plan;
    final set = log.sets.lastOrNull;
    return PlannedLoad(set?.kg ?? log.loadKg!, dumbbells: set?.dumbbells, at: log.at);
  }

  /// Evdeki dambıllar pencerede değişmiş olabilir.
  void _readHome() => _c
    ..ownedLoads = _profile.dumbbells ?? const []
    ..ownedDumbbells = _profile.dumbbellCount
    ..bar = _profile.bar;

  /// Motorun ağırlık tavsiyesi hareketten önce söylenir. Önerilen kilo belliyse
  /// (halter ya da evdeki dambıllar) "Bugün 12 kg ile dene" ('tryKg') denir; kişi
  /// başka ağırlık seçtiyse söylenmez.
  MoveTip? _loadAdvice(Exercise e) {
    // Kendi seansında ağırlık kişinindir: öneri yalnız söylenir, uygulanmaz.
    if (widget.journey == null && _program == null && _maker == null) {
      final reps = _c.item.plannedAmount;
      final tip = _tips.putIfAbsent(
        (e.id, reps, _c.load),
        () => ExerciseGoal.tip(e, _progress.exerciseLog, reps: reps, kg: _c.load, goal: _profile.goals.firstOrNull, dumbbells: _profile.dumbbells ?? const [], now: DateTime.now()),
      );
      // Kamera seti yazılan tekrarda kapatır; fazlası orada değil, seansı düzenlerken seçilir.
      return tip?.reps != null && _tracked ? null : tip;
    }
    final info = widget.journey?.infoFor(e.id), goal = info == null ? _goal(e) : null;
    final advice = info?.loadAdvice ?? goal?.advice.name, kg = _suggested(e);
    if (!const ['heavier', 'lighter'].contains(advice)) return null;
    final last = _lastTime(e)?.workKg;
    final changed = kg != null && kg != last;
    if (changed) return _c.load == kg ? (key: 'tryKg', kg: kg, reps: null) : null;
    return _c.load == null || _c.load == last ? (key: advice!, kg: null, reps: null) : null;
  }

  final Map<(String, int, double?), MoveTip?> _tips = {};

  /// Bugün önerilen ağırlık: kişisel planın, hazır programın ya da kurulan seansın.
  double? _suggested(Exercise e) => widget.journey?.infoFor(e.id)?.loadKg ?? _goal(e)?.loadKg;

  /// Hazır programdaki ya da kurulan seanstaki hareketin hedefi; seans boyunca aynı kalır.
  ExerciseGoal? _goal(Exercise e) {
    final p = _program, m = _maker;
    if (p == null && m == null) return null;
    return _goals.putIfAbsent(
      e.id,
      () => m != null ? m.goalOf(e) : ExerciseGoal.forProgram(p!, e, _progress.exerciseLog, dumbbells: _profile.dumbbells ?? const [], now: DateTime.now()),
    );
  }

  final Map<String, ExerciseGoal> _goals = {};

  /// Bu seansın hareket kayıtları; [before] verilirse yalnız bitmiş hareketler.
  /// Yarım kalan ilk bölümün henüz geçmişe yazılmamış kayıtları da eklenir.
  List<ExerciseLog> _logs({int? before}) {
    final journey = widget.session.programId == BodyProgress.journeyId;
    return [
      ...?widget.resume?.point.logs,
      // İlk bölüm geçmişe yazılmadan kapandıysa oradaki ağrı işaretleri de kalır.
      if (widget.resume case final r? when r.point.recordAt == null) ...r.point.discomfortLogs(_progress.journeyFrom),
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
  late final BodyProfile _profile;
  late final Map<String, Exercise> _library;
  late final Program? _program;
  late final SessionMaker? _maker;

  /// Değiştirme ve kolaylaştırmanın kurucusu: hazırlanan ya da kaydedilmiş seansın seçimi.
  late final SessionMaker? _swaps;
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

  /// Koçun son tekrar saydığı an (antrenman saniyesi): süreli setlerde süre ancak
  /// hareket gerçekten yapılırken işler.
  int? _lastRepAt;
  int _workStartedAt = 0;
  int _lastReps = 0;

  /// Kameranın sayamadığı hareketler: bu seansta tempoyla sayılır, set takılmaz.
  /// true: kişi hiç yerini alamamıştı; koç onu görürse sonraki sette yeniden sayar.
  final Map<String, bool> _byTempo = {};

  /// Sayaç ne zamandır yerinde sayıyor (antrenman saniyesi).
  int? _stuckSince;

  /// Kamera ne zamandır açılamıyor ya da görüntü göndermiyor.
  int? _cameraBadSince;

  /// Bu sete başlarken görülen form hataları: set bitince yenileri ayrılır.
  Map<String, int> _faultsBefore = const {};

  /// Koçun konuşma sırası: sayı ile uyarı birbirini yarıda kesmez.
  late final CoachSpeech _speech = CoachSpeech((text, {required interrupt}) => _voice.say(text, interrupt: interrupt));
  final _clock = Stopwatch()..start();
  int get _now => SessionPlayerScreen.debugNow?.call() ?? _clock.elapsedMilliseconds;

  /// Bu seansın kamera oturum kimliği: ücretsiz hak seans başına bir kez,
  /// kamera kişiyi ilk kez takip ettiğinde harcanır (bkz. [CoachAccess]).
  final String _coachSessionId = newCoachSessionId();

  MovementSpec? _specFor(Exercise e) => CoachLauncher.isAvailable(e) ? CoachSpecs.byAnalyzerKey(e.camera.analyzerKey) : null;

  /// Şu anki hareket kamerayla izleniyor mu?
  bool get _tracked => _coach != null && _coachExId == _c.item.exercise.id;

  /// Sayaç kameradan mı ilerliyor? Kameranın sayamadığı harekette tempo sürer.
  bool get _byCamera => _tracked && !_byTempo.containsKey(_c.item.exercise.id);

  @override
  void initState() {
    super.initState();
    LocalOwner.addOpen(_saveOpen);
    _progress = context.read<BodyProgress>();
    _guest = GuestMode.isGuest(context);
    _isWorkout = GuestMode.isWorkout(context, widget.session);
    final profile = _profile = context.read<BodyProfile>();
    _library = context.read<BodyContent>().exercises;
    _program = context.read<BodyContent>().program(widget.session.programId ?? '');
    _maker = widget.made == null ? null : makerFor(context, widget.made!);
    _swaps = _maker ?? (widget.rules == null ? null : makerFor(context, widget.rules!));
    _voice = EvenlyVoice(enabled: profile.voiceGuide);
    _c = SessionPlayerController(
      items: widget.resume?.items ?? widget.session.items,
      library: context.read<BodyContent>().exercises,
      onEvent: _onEvent,
      reported: widget.resume?.point.discomfortIds ?? widget.reported,
      fitEasier: _fitEasier,
    )
      ..trained = profile.experience == Experience.regular
      // Devam eden kişi ısınmıştır: hazırlık seti yalnız baştan başlayan seansta.
      ..coldStart = widget.resume == null && profile.skipEnds && !widget.session.items.any((i) => i.block == BlockKind.warmup)
      ..startLoad = ((e) => profile.startLoads[e.id])
      ..startKg = ((e) => profile.startKg(e, planned: widget.journey != null || widget.made != null))
      // Düşük enerjili günde kilo aranmaz.
      ..seeksLoad = ((e, start) => !widget.lowEnergy && _progress.seeksLoad(e, start))
      ..onStart = ((e, v) => profile.saveStart(e.id, v))
      ..lastTime = _lastTime
      ..race = _race
      ..suggestedLoad = _suggested
      ..plannedLoad = _plannedLoad
      ..loadAdvice = _loadAdvice
      ..addListener(_onChange);
    _readHome();
    WakelockPlus.enable().catchError((_) {});
    _interruptions.start();
    if (!ResumeStore.instance.loaded) ResumeStore.instance.load();
    if (widget.coach && SessionPlayerScreen.coachAvailable(widget.session)) _enableCoach();
    // Kamerada başlatan, kişinin yerini almasıdır; kamerasız kişi "Hazırım" der.
    _c.holdReady = !_byCamera;
    if (widget.resume == null && _isWorkout) FirstWorkout.started(_progress, guest: _guest);
    _log('workout_start', {'items': widget.session.items.length, if (widget.resume != null) 'resumed': 1});
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      _lang = evLang(context);
      await _voice.init(_lang);
      if (!mounted) return;
      if (!_c.paused) {
        final place = _placeText();
        _say([(_c.waitsReady ? 'ev.voice.position' : 'ev.voice.getReady').tr(args: [_c.item.exercise.name.of(_lang)]), if (_prepText() case final p?) p, if (place != null) place].join('. '), priority: 6);
      }
      _c.start();
    });
  }

  void _enableCoach({bool announce = false}) {
    final first = widget.session.items.map((it) => _specFor(it.exercise)).whereType<MovementSpec>().first;
    // Poz modeli: geliştirici menüsünde seçilen (varsayılan ML Kit Base).
    _coach = LiveCoachController(spec: first, source: MethodChannelPoseSource(), onSpeak: _onCoachSpeak, model: CoachDevSettings.instance.effectiveModel)
      ..addListener(_onCoachChange);
    _c
      ..canStartWork = _coachSeesYou
      ..canCountWork = _coachInPosition;
    _coachExId = null;
    _lastView = null;
    _syncCoach(announce: announce);
  }


  void _toggleVoice() {
    setState(() => _voice.enabled = !_voice.enabled);
    context.read<BodyProfile>().setVoice(_voice.enabled);
    if (!_voice.enabled) _voice.stop();
  }

  Future<void> _toggleCoach() async {
    if (_coach != null) {
      _dropCoach();
      // Kamerayı kapatan telefonun başındadır: yerini alana kadar hareket başlamaz.
      _c
        ..askReady()
        ..startLeadIn();
      _profile.setCamera(false);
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
      setState(() => _enableCoach(announce: true));
      if (_byCamera) _c.holdReady = false;
      _profile.setCamera(true);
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
    if (spec == null) {
      _c.setCameraMode(false);
      _coachExId = null;
      return;
    }
    // Duruş ve genel hareketlilik izlenen harekette tekrar sayılmaz: tempo sayar,
    // kişi hareketi bırakınca durur.
    if (_byTempo[ex.id] == true && _coachExId == ex.id && coach.output?.state == CoachState.active) _byTempo.remove(ex.id);
    _c.setCameraMode(countsReps(spec) && !_byTempo.containsKey(ex.id));
    if (_coachExId != ex.id) {
      coach.switchSpec(
        spec,
        targetHoldMs: _c.isReps ? null : _c.dosage.amount * 1000,
        prescribedRepMs: _c.isReps ? _c.dosage.secondsPerRep * 1000 : null,
      );
      _coachExId = ex.id;
      // Set ortasında açıldıysa kamera kalınan tekrardan sayar.
      _repBase = _c.phase == PlayerPhase.work ? -_c.reps : 0;
      _lastReps = 0;
      _lastRepAt = null;
      _stuckSince = null;
      _faultsBefore = const {};
      _placeDue = announce;
    }
  }

  /// Yeni harekette kameraya göre duruş, sayaç başlamadan hemen önce söylenir.
  bool _placeDue = false;

  /// Yerini alma cümlesinin söylendiği an (kalan saniye): 3-2-1'den önce biter.
  static const _placeAt = 9;

  void _announcePlace() {
    if (!_placeDue || !_tracked || _c.phase == PlayerPhase.work || _c.phase == PlayerPhase.done || _c.remaining > _placeAt || _speech.busy(_now)) return;
    _say(_placeText()!, priority: 6);
  }

  /// "Önce 5 kiloyla hafif bir hazırlık seti"; hazırlık yoksa null.
  String? _prepText() {
    final p = _c.prep;
    return p == null ? null : (p.kg == null ? 'ev.voice.prepFree'.tr() : 'ev.voice.prep'.tr(args: [kgNumber(p.kg!, _lang)]));
  }

  /// "Kameraya yan dön. Sırtüstü uzan"; açı değişmediyse yalnız duruş.
  String? _placeText() {
    if (!_tracked) return null;
    _placeDue = false;
    final spec = _coach!.spec, turn = _lastView != spec.view;
    _lastView = spec.view;
    return [if (turn) 'ev.view.${spec.view.name}'.tr(), 'ev.cue.${spec.startCue}'.tr()].join('. ');
  }

  /// Kamera bu deseni sayar mı? (Duruş ve genel hareketlilik sayılmaz.)
  static bool countsReps(MovementSpec s) => s.pattern is! HoldPattern && s.pattern is! ActivityPattern;

  /// Kameranın toplam sayımı. İki yana birden yapılan eğilmede her taraf bir sayılır.
  /// [newSet]: yarım kalan eğilme yeni sete taşınmaz.
  static int _countOf(MovementSpec s, AnalyzerOutput o, {bool newSet = false}) =>
      s.pattern is AlternatingHoldPattern ? o.reps * 2 + (newSet ? 0 : o.doneSides.length) : o.reps;

  /// Son tekrar az önce söylendi mi: set kapanırken "10" yarıda kesilmez.
  int _countedAt = -1000;
  bool get _justCounted => _now - _countedAt < 300;

  /// Oynatıcının kendi cümlesi: koçun bekleyen sözlerini düşürür.
  void _say(String text, {bool interrupt = true, int priority = 3}) {
    if (_voice.enabled) _speech.announce(text, _now, interrupt: interrupt, priority: priority);
  }

  void _speakCue(Cue cue, String text) {
    if (_voice.enabled) _speech.speak(cue, text, _now);
  }

  /// Koç kişiyi görüp kalibre oldu mu? Kamerasız harekette beklenmez.
  bool _coachSeesYou() => !_byCamera || (_coach?.output?.state == CoachState.active && !identical(_coach?.output, _stale));

  /// Süreli sette süre işlesin mi: tutuşta pozisyondayken, kardiyoda hareket
  /// sürerken, diğerlerinde kişi takip edilirken.
  bool _coachInPosition() {
    if (!_byCamera) return true;
    final out = _coach?.output;
    if (out == null || identical(out, _stale) || out.state != CoachState.active) return false;
    // Başlarken ilk tekrar tamamlanana kadar da süre işler.
    final sinceRep = _c.totalSeconds - (_lastRepAt ?? _workStartedAt);
    return switch (_coach!.spec.pattern) {
      HoldPattern() => out.phase == 'holding',
      ActivityPattern() => out.phase == 'moving',
      // Tekrarlı desen ama süreli doz (ör. ayak bileği çevirme 30 sn): süre,
      // koç son birkaç saniyede bir tekrar saydıysa işler.
      AlternatingHoldPattern() => sinceRep < 10,
      _ => sinceRep < 6,
    };
  }

  void _onCoachSpeak(Cue cue) {
    // Tekrar sayısını oynatıcı söyler; koç çalışma sırasında, başlamayı
    // beklerken de yalnız konum ipuçlarını söyler.
    // Tempoyla sürerken susar: göremediği kişiye konum söylemez.
    if (!_byCamera || cue.kind == CueKind.rep) return;
    if (_c.phase != PlayerPhase.work && !(cue.kind == CueKind.positioning && _c.waitingForCoach)) return;
    // "Güzel. Yavaşça indir" yalnız ilk setin ilk iki tekrarında: yolu gösterir, sonra susar.
    if (cue.key == 'reached' && (_c.setIndex > 0 || _c.reps >= 2)) return;
    _speakCue(cue, cueText(cue));
  }

  /// Koç takılıp antrenmanı bekletmesin: kamera açılmazsa kamerasız, kişi görüldüğü
  /// hâlde hareket sayılamazsa tempoyla sürülür. Her saniye bakılır.
  void _watchCoach() {
    final coach = _coach;
    if (coach == null || _c.paused || _c.phase == PlayerPhase.done) {
      _stuckSince = _cameraBadSince = null;
      return;
    }
    final now = _c.totalSeconds;
    final bad = !coach.suspended && (coach.phase == LiveCoachPhase.error || coach.phase == LiveCoachPhase.starting || coach.stalled);
    if (!bad) _cameraBadSince = null;
    if (bad && now - (_cameraBadSince ??= now) >= (coach.phase == LiveCoachPhase.error ? 2 : SessionPlayerScreen.cameraGrace)) {
      _cameraBadSince = null;
      _dropCoach();
      _say('ev.voice.cameraOff'.tr());
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(SnackBar(content: Text('ev.voice.cameraOff'.tr())));
      return;
    }
    final out = coach.output;
    final idle = _byCamera && (_c.waitingForCoach || (_c.phase == PlayerPhase.work && _c.workProgress == 0));
    if (!idle) {
      _stuckSince = null;
      return;
    }
    final waited = now - (_stuckSince ??= now);
    final seen = out?.frame != null;
    if (seen && waited >= SessionPlayerScreen.countGrace) {
      _byTempo[_c.item.exercise.id] = _c.waitingForCoach;
      _stuckSince = null;
      if (_c.phase == PlayerPhase.work) {
        if (_c.cameraReps) _c.continueByTempo();
        _say('ev.voice.tempoNow'.tr());
      }
      _log('coach_tempo_fallback', {'exercise': coach.spec.id});
    } else if (!seen && _c.waitingForCoach && waited >= SessionPlayerScreen.absentGrace) {
      // Kimse gelmedi: koç boş odaya konuşup durmaz.
      _stuckSince = null;
      _pauseNote = 'ev.player.lostPaused'.tr();
      _autoPause();
    }
  }

  /// Form hatası çoğaldıysa sonraki sette neye dikkat edileceği söylenir.
  String? _nextSetCare() {
    if (!_byCamera) return null;
    final low = _coach!.analyzer.summary().lowConfidenceFaults;
    final top =
        _setFaults().entries.where((e) => e.value >= 2 && !low.contains(e.key)).toList()
          ..sort((a, b) => b.value.compareTo(a.value));
    return top.isEmpty ? null : 'ev.cue.${top.first.key}'.tr();
  }

  Map<String, int> _setFaults() => {
    for (final e in (_coach?.analyzer.summary().faultCounts ?? const <String, int>{}).entries) e.key: e.value - (_faultsBefore[e.key] ?? 0),
  };

  void _onCoachChange() {
    _watchCamera();
    final out = _coach?.output;
    if (out == null || !_tracked) return;
    // Kamera gerçekten kullanıldı (ilk sayılan tekrar ya da yeterli tutuş):
    // bu seansın hakkı bir kez harcanır. Kalibrasyon ya da yalnız görünmek saymaz.
    if (out.state == CoachState.active && FreeTier.coachUseQualifies(reps: out.reps, heldMs: out.heldMs, doneSides: out.doneSides.length)) {
      final access = context.read<CoachAccess>();
      if (BodyV2Access.spends(made: widget.made != null) && !access.claimed(_coachSessionId)) access.claim(_coachSessionId, isPremium: isPremium(context));
    }
    final n = _countOf(_coach!.spec, out);
    if (n > _lastReps) _lastRepAt = _c.totalSeconds;
    _lastReps = n;
    _c.setCameraReps(n - _repBase);
    _speech.pump(_now);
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
        _say('ev.player.lostPaused'.tr());
      } else {
        _pauseNote = null;
      }
    });
  }

  Future<void> _switchCamera() async {
    final coach = _coach;
    if (coach == null || coach.phase != LiveCoachPhase.running) return;
    _front = !_front;
    coach.phase = LiveCoachPhase.idle;
    // Açı ve uzaklık değişti: kişi yeniden ölçülür, sayılmış tekrarlar kalır.
    coach.recalibrate();
    await coach.source.stop();
    await _afterStart(coach, coach.start(front: _front));
  }

  /// Kamerayı kapatır; antrenman kaldığı tekrardan ve saniyeden kamerasız sürer.
  void _dropCoach() {
    final old = _coach;
    if (old == null) return;
    setState(() => _coach = null);
    _coachExId = null;
    _speech.reset();
    _c
      ..canStartWork = null
      ..canCountWork = null
      ..setCameraMode(false);
    old.removeListener(_onCoachChange);
    old.dispose();
    _watchCamera();
  }

  void _onEvent(PlayerEvent e, SessionPlayerController c) {
    // Güvenlik durdurması: ne "sıradaki hareket" ne de "harika iş" söylenir.
    if (_stoppedForSafety) return;
    final name = c.item.exercise.name.of(_lang);
    if (const {PlayerEvent.restStarted, PlayerEvent.sideSwitch, PlayerEvent.workStarted}.contains(e)) _syncCoach();
    // Her setin ardından yazılır: pil biterse ya da uygulama kapanırsa yapılan kaybolmaz.
    if (e == PlayerEvent.restStarted || e == PlayerEvent.workStarted) _saveResume(auto: true);
    switch (e) {
      case PlayerEvent.workStarted:
        HapticFeedback.mediumImpact();
        _placeDue = false;
        _stuckSince = null;
        _lastRepAt = null;
        _workStartedAt = c.totalSeconds;
        final coach = _tracked ? _coach : null;
        if (coach != null) {
          coach.newSet();
          final out = coach.output;
          _lastReps = out == null ? 0 : _countOf(coach.spec, out, newSet: true);
          _repBase = _lastReps;
          _faultsBefore = coach.analyzer.summary().faultCounts;
        }
        final ex = c.item.exercise;
        // İlk sette nasıl yapılacağı: önce tempo biçimi, yoksa hareketin kısa ipucu.
        final cue = c.setIndex > 0 || c.side > 0 || c.prepared || c.item.block != BlockKind.main ? null : styleCue(ex, c.dosage.style) ?? ex.cue.of(_lang);
        final go = !c.isReps
            ? 'ev.voice.go'.tr()
            : (c.target > c.dosage.amount ? 'ev.voice.goAlternate' : 'ev.voice.goReps').tr(args: ['${c.target}']);
        final tempo = _tracked && _byTempo.containsKey(ex.id) && c.setIndex == 0 && c.side == 0 ? '${'ev.voice.tempoNow'.tr()}. ' : '';
        _say('$tempo$go${cue == null || cue.isEmpty ? '' : '. $cue'}', priority: 6);
      case PlayerEvent.rep:
        final left = c.target - c.reps;
        final note = left == 3 && c.target >= 8 ? 'ev.voice.last3'.tr() : (left == 1 && c.target >= 5 ? 'ev.voice.lastOne'.tr() : null);
        _speakCue(const Cue('rep', CueKind.rep), note == null ? '${c.reps}' : '${c.reps}. $note');
        _countedAt = _now;
        // Geçmişteki sen geride kaldı.
        if (c.rivalReps case final n? when c.reps == n + 1) HapticFeedback.mediumImpact();
      case PlayerEvent.targetMet:
        HapticFeedback.mediumImpact();
        _say('ev.voice.targetMet'.tr(), interrupt: false);
      case PlayerEvent.countdown:
        // Kamerayla başlarken geri sayım yok: başlatan, kişinin yerini alması.
        if (c.phase == PlayerPhase.ready && _byCamera) return;
        _say('${c.leadIn > 0 ? c.leadIn : c.remaining}');
      case PlayerEvent.sideSwitch:
        HapticFeedback.lightImpact();
        _say('ev.voice.switchSide'.tr(), interrupt: !_justCounted);
      case PlayerEvent.restStarted:
        HapticFeedback.lightImpact();
        final care = c.setIndex > 0 || c.changesUp ? _nextSetCare() : null, asked = c.asked;
        if (c.changesUp) {
          final kg = c.load;
          _say([kg == null ? 'ev.voice.restSet'.tr() : 'ev.voice.prepDone'.tr(args: [kgNumber(kg, _lang)]), if (care != null) care].join('. '), interrupt: !_justCounted);
          return;
        }
        // Yeni harekette tek soru sesle de sorulur; form uyarısı varsa ardından gelir.
        final ask = asked == null ? null : [if (c.asksKg) 'ev.start.askKg'.tr() else 'ev.start.voiceAsk'.tr(args: [kgNumber(c.askedKg!, _lang)]), if (care != null) care].join(' ');
        _say(ask ?? (care != null ? 'ev.voice.nextSetCare'.tr(args: [care]) : (c.setIndex > 0 ? 'ev.voice.restSet'.tr() : ['ev.voice.restNext'.tr(args: [name]), if (_prepText() case final p?) p].join('. '))), interrupt: !_justCounted);
      case PlayerEvent.finished:
        HapticFeedback.heavyImpact();
        // Geçmişe yazılmayacak kadar kısa seansta rekor da söylenmez.
        final counts = (widget.resume?.point.workSeconds ?? 0) + c.workSeconds >= ResumePoint.minRecordSeconds;
        final record = counts && sessionWins(_logs(), _progress.exerciseLog, _library).any((w) => w.$2.record);
        _say((record ? 'ev.voice.doneRecord' : 'ev.voice.done').tr());
      case PlayerEvent.loadFelt:
        final s = c.step!, kg = kgNumber(s.to, _lang);
        _say((s.found ? 'ev.start.voiceFound' : (c.itemIndex == s.index ? 'ev.start.voiceNext' : 'ev.start.voiceLater')).tr(args: [kg]));
    }
  }

  /// Süreli sette yarı ve son on saniye.
  void _timeNotes() {
    if (_c.phase != PlayerPhase.work || _c.isReps || _c.workTimePaused || _c.remaining == _notedAt || _c.item.exercise.isBreathing) return;
    final note =
        _c.target >= 30 && _c.remaining == 10
            ? 'ev.voice.last10'.tr()
            : _c.target >= 40 && _c.remaining == _c.target ~/ 2
            ? 'ev.voice.half'.tr()
            : null;
    if (note == null) return;
    _notedAt = _c.remaining;
    _speakCue(const Cue('time', CueKind.progress, priority: 1), note);
  }

  int? _notedAt;
  bool _waited = false;

  void _onChange() {
    if (_c.phase != PlayerPhase.work) _notedAt = null;
    // Dinlenirken söylenmeyen konum uyarısı, beklemeye geçince hemen söylenebilsin.
    if (_c.waitingForCoach && !_waited) _coach?.analyzer.cues.reset();
    _waited = _c.waitingForCoach;
    _speech.pump(_now);
    _announcePlace();
    _timeNotes();
    _watchCoach();
    if (_c.phase == PlayerPhase.done && !_navigated) {
      _navigated = true;
      if (!_mine) return; // hesap değişti: kimsenin geçmişine yazılmaz
      final run = widget.resume;
      final sessionDone = run == null ? _c.completedItems : run.point.completedItems + run.completedOfSession(_c);
      final session = widget.session.without(_waived);
      final full = !_stoppedForSafety && sessionDone >= session.items.length;
      // Tamamlandı ya da güvenlik nedeniyle durdu: devam yok. Erken bitirildiyse
      // kalınan yer saklanır (devam bugün teklif edilir).
      if (full || _stoppedForSafety) {
        ResumeStore.instance.clear(key: _resumeKey);
      } else {
        _saveResume();
      }
      _log('workout_complete', {
        // 0: erken bitirildi. "Bitirme oranı" yalnız full = 1 ile hesaplanır.
        'full': full ? 1 : 0,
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
            session: session,
            seconds: (run?.point.seconds ?? 0) + _c.totalSeconds,
            workSeconds: (run?.point.workSeconds ?? 0) + _c.workSeconds,
            completedItems: sessionDone,
            easierSwaps: (run?.point.easierSwaps ?? 0) + _c.easierSwaps,
            resumeKey: _resumeKey,
            mergeWith: run?.point.recordAt,
            journey: widget.journey,
            make: widget.made?.mode,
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
      'kind': pid == BodyProgress.journeyId ? 'journey' : (pid ?? (widget.made == null ? 'quick' : 'make_${widget.made!.mode.name}')),
      'coach_on': _coach != null ? 1 : 0,
      ...params,
    });
  }

  String get _resumeKey => widget.resume?.point.key ?? ResumePoint.keyOf(widget.session);

  /// Seans başladığında telefondaki kişi; hesap değişirse bu seans artık yazılmaz.
  final int _epoch = LocalOwner.epoch.value;
  bool get _mine => _epoch == LocalOwner.epoch.value;

  /// Hesap değişmeden hemen önce (bkz. [LocalOwner.saveOpen]).
  Future<void> _saveOpen() async => _navigated ? null : await _saveResume(closing: true);

  /// Kalınan yeri cihaza yazar.
  ///
  /// Başka bir seansın bugün devam edilebilir kaydı, bu seans sürerken ezilmez
  /// ([auto], kısa molalar); bu seans yarım kalırsa önce o geçmişe yazılır.
  /// [closing]: oynatıcı kapanıyor, bu seansa dönülmeyecek.
  Future<void> _saveResume({bool auto = false, bool closing = false}) async {
    final p = _mine ? _resumePoint() : null;
    if (p == null) return;
    final store = ResumeStore.instance, other = store.point(_library);
    if (other != null && other.key != p.key) {
      final waiting = resumeModeFor(other, DateTime.now()) != ResumeMode.none;
      if (waiting && (auto || p.items.length < ResumePoint.minItems)) return;
      // Mola, tek seans ya da hazırlanan seans, planın bekleyen seansının yerini almaz: geçmişe yazılır.
      if (waiting && (!p.offered || (other.onToday && !p.onToday))) {
        if (closing) await ResumeStore.writeUnfinished(p, _progress, basis: _profile.energyBasis, lang: _lang);
        return;
      }
      final old = store.settle(_progress, _library, basis: _profile.energyBasis, lang: _lang, force: true);
      await Future.wait([store.save(p), old]);
      return;
    }
    await store.save(p);
  }

  /// Kişinin planındaki seans: yolculuk ya da başlattığı haftalık program.
  bool get _inPlan {
    final id = widget.session.programId;
    return id != null && (id == BodyProgress.journeyId || id == _progress.activeProgramId);
  }

  /// Toptan atlanan ısınma ve soğuma adımlarının asıl seanstaki yeri.
  Set<int> get _waived {
    final run = widget.resume;
    return run == null ? _c.waivedAt : {for (final i in _c.waivedAt) if (run.sourceIndex[i] >= 0) run.sourceIndex[i]};
  }

  void _skipBlock() {
    if (_c.prep != null) {
      _log('workout_action', {'action': 'skipPrep'});
      return _c.skipPrep();
    }
    _log('workout_action', {'action': _c.item.block == BlockKind.warmup ? 'skipWarmup' : 'skipCooldown'});
    _c.skipBlock();
  }

  /// Şu an bırakılırsa saklanacak nokta.
  ResumePoint? _resumePoint() {
    if (_stoppedForSafety || _c.items.isEmpty) return null;
    final run = widget.resume;
    final idx = run == null ? _c.itemIndex : run.sourceItem(_c.itemIndex);
    // Devamda başa eklenen ısınma asıl seansa sayılmaz; toptan atlanan adımlar da geri gelmez.
    final all = run == null ? _c.items : _mergedItems(run), waived = _waived;
    final items = [for (var i = 0; i < all.length; i++) if (!waived.contains(i)) all[i]];
    if (idx >= all.length || items.isEmpty) return null;
    final at = idx - waived.where((i) => i < idx).length;
    final closed = [
      for (final l in _logs(before: _c.itemIndex))
        if (!l.discomfort) l,
    ];
    return ResumePoint(
      key: _resumeKey,
      programId: widget.session.programId,
      sessionIndex: widget.session.sessionIndex,
      title: widget.session.title,
      items: items,
      itemIndex: at < items.length ? at : items.length - 1,
      seconds: (run?.point.seconds ?? 0) + _c.totalSeconds,
      workSeconds: (run?.point.workSeconds ?? 0) + _c.workSeconds,
      completedItems: run == null ? _c.completedItems : run.point.completedItems + run.completedOfSession(_c),
      easierSwaps: (run?.point.easierSwaps ?? 0) + _c.easierSwaps,
      discomfortIds: {..._c.reportedIds},
      lowEnergy: widget.lowEnergy,
      savedAt: DateTime.now(),
      recordAt: run?.point.recordAt,
      logs: closed,
      offered: _inPlan || widget.made != null,
      made: widget.made,
      rules: widget.rules,
      open: _logs(before: _c.itemIndex + 1).where((l) => l.exerciseId == _c.item.exercise.id && l.setsDone > 0 && !l.discomfort && !closed.any((x) => x.exerciseId == l.exerciseId)).firstOrNull,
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
      _saveResume(closing: true);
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
    if (v) _speech.reset(); // yarıda kesilen cümle, devamda söylenecekleri bekletmesin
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
      (work >= ResumePoint.minRecordSeconds ? 'ev.player.endSaved' : 'ev.player.endShort').tr(),
      if (point != null && ResumeRun.build(point, DateTime.now()) != null) 'ev.player.endKept'.tr(),
    ].join(' ');
  }

  /// Ağırlık penceresi: [done] az önceki setin, değilse sıradaki hareketin ağırlığı.
  /// Açıkken sayaç durur; o sırada uygulamadan çıkıldıysa antrenman kendiliğinden sürmez.
  Future<void> _openLoad({bool done = false}) async {
    if (_c.phase == PlayerPhase.done || _pauseOpen) return;
    final last = done ? _c.editable : null;
    _pauseOpen = true;
    _setPaused(true);
    final v = await _pickLoad(done: last);
    _pauseOpen = false;
    if (!mounted) return;
    if (v != null) last == null ? _c.setLoad(v.kg, dumbbells: v.dumbbells) : _c.editLastSet(kg: v.kg, dumbbells: v.dumbbells);
    if (_recalibrate || _interruptions.inBackground) return _openPause();
    _goOn();
  }

  /// Antrenman sürer. Set yarıda durduysa kamerasız kişi önce yerini alır: 3, 2, 1.
  void _goOn() {
    if (!_byCamera) _c.startLeadIn();
    _setPaused(false);
  }

  /// "Nasıl yapılır?": açıkken sayaç durur. Hareket sürüyorsa kapanınca 3'ten sayılır.
  Future<void> _openHowTo() async {
    if (_c.phase == PlayerPhase.done || _pauseOpen) return;
    _pauseOpen = true;
    _setPaused(true);
    _voice.stop();
    _log('workout_action', {'action': 'howTo'});
    await showHowTo(context, _c.item.exercise, _lang);
    _pauseOpen = false;
    if (!mounted) return;
    if (_recalibrate || _interruptions.inBackground) return _openPause();
    _goOn();
  }

  Future<LoadChoice?> _pickLoad({(BuiltItem, int, SetResult)? done}) async {
    final v = await showLoadSheet(
      context,
      exercise: done?.$1.exercise ?? _c.item.exercise,
      lang: _lang,
      current: done == null ? _c.load : done.$3.kg,
      dumbbells: done == null ? _c.dumbbellsAt(_c.itemIndex) : done.$3.dumbbells,
    );
    if (mounted) _readHome();
    return v;
  }

  /// "Hareket zor geldi" (ağırlıklı hareket): önce daha hafif ağırlık, sonra daha az
  /// tekrar, varsa daha kolay hareket. Ağrı ayrı düğmededir.
  List<EaseOption> _easeOptions() {
    if (!tracksLoad(_c.item.exercise)) return const [];
    final lighter = _c.lighterOption, fewer = _c.fewerOption, easier = _c.easierOption;
    final cut = '${_c.dosage.amount} → $fewer';
    return [
      if (lighter != null)
        (icon: Icons.fitness_center_rounded, label: 'ev.player.easeTo'.tr(args: [kgLabel(lighter, _lang)]), action: PauseAction.lighter)
      else if (_c.picksLighter)
        (icon: Icons.fitness_center_rounded, label: 'ev.player.easePick'.tr(), action: PauseAction.pickLighter),
      if (fewer != null)
        (
          icon: Icons.remove_rounded,
          label: _c.isReps ? 'ev.player.easeReps'.tr(args: [cut]) : 'ev.player.easeTime'.tr(args: ['ev.unit.sec'.tr(args: [cut])]),
          action: PauseAction.fewer,
        ),
      if (easier != null) (icon: Icons.south_rounded, label: 'ev.player.easeMove'.tr(args: [easier.name.of(_lang)]), action: PauseAction.easier),
    ];
  }

  Future<void> _openPause() async {
    if (_c.phase == PlayerPhase.done || _pauseOpen) return;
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
    _goOn();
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
        ease: _easeOptions(),
        canSwap: _c.item.block == BlockKind.main && _alternatives(_c.item.exercise.id).isNotEmpty,
        endNote: _endNote(),
        note: _pauseNote,
      );
      if (!mounted) return false;
      if (action != null && action != PauseAction.resume && action != PauseAction.pain) _log('workout_action', {'action': action.name});
      switch (action) {
        case PauseAction.easier:
          _c.makeEasier();
          _say('ev.voice.getReady'.tr(args: [_c.item.exercise.name.of(_lang)]));
        case PauseAction.lighter:
          _useLighter(_c.lighterOption!);
        case PauseAction.pickLighter:
          final v = await _pickLoad();
          if (!mounted) return false;
          // Seçim yapılmadan kapatıldı: duraklatmaya dönülür.
          if (v == null) continue;
          _useLighter(v.kg, dumbbells: v.dumbbells);
        case PauseAction.fewer:
          _c.useFewer();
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
        case PauseAction.howTo:
          await showHowTo(context, _c.item.exercise, _lang);
          continue;
        case PauseAction.resume:
          break;
        case null:
          continue;
      }
      return true;
    }
  }

  void _useLighter(double kg, {int? dumbbells}) {
    final again = _c.phase == PlayerPhase.work;
    _c.useLighter(kg, dumbbells: dumbbells);
    if (again) _say('ev.voice.getReady'.tr(args: [_c.item.exercise.name.of(_lang)]));
  }

  bool _stoppedForSafety = false;

  List<SwapOption> _alternatives(String id, {bool afterDiscomfort = false}) {
    final js = widget.journey, maker = _swaps;
    // Bu seansta ağrı bildirilen hareket hiçbir listeden geri gelmez; ağrıda
    // bildirilmek üzere olan hareketin başka kimlikleri de önerilmez.
    List<SwapOption> open(List<SwapOption> all) => [
      for (final o in all)
        if (!_c.isReported(o.exercise) && !(afterDiscomfort && SameMovement.isIn(o.exercise, [id]))) o,
    ];
    if (maker != null) return open(maker.alternatives(BuiltSession(title: widget.session.title, items: _c.items), id, afterDiscomfort: afterDiscomfort));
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
    return open(all);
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
      persist: _swaps == null,
      currentDose: '${_c.item.sets} × ${dosageLabel(_c.dosage)}',
    );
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
    _say('ev.voice.getReady'.tr(args: [o.exercise.name.of(_lang)]));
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
        _say('ev.voice.getReady'.tr(args: [o.exercise.name.of(_lang)]));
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
            builder: (context, _) => _player(context),
          ),
        ),
      ),
    );
  }

  Widget _player(BuildContext context) {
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
          onSkipBlock: _skipBlock,
          onHowTo: _openHowTo,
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
      onSkipBlock: _skipBlock,
      onHowTo: _openHowTo,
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
    if (c.prep != null) {
      parts.add('ev.player.prepSet'.tr());
    } else if (it.sets > 1) parts.add('ev.player.setOf'.tr(args: ['${c.setIndex + 1}', '${it.sets}']));
    if (c.sided) parts.add('ev.player.side'.tr(args: ['${c.side + 1}']));
    if (parts.isEmpty) parts.add(dosageLabel(it.dosage));
    return parts.join(' · ');
  }
}
