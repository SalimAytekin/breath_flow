import 'dart:math' as math;

import 'package:breathe_flow/evenly/access/free_tier.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../evenly/glass/evenly_glass.dart';
import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/ev_sheet.dart' show evPanelDecoration;
import '../../../evenly/widgets/evenly_widgets.dart';
import '../../body/ui/body_common.dart' show coachMovesText;
import '../../body/ui/session_player_view.dart';
import '../../body/application/evenly_voice.dart';
import '../../body/domain/body_models.dart';
import '../../body/application/body_state.dart' show CoachAccess;
import '../../../evenly/access/evenly_access.dart';
import 'dart:async';
import 'dart:io' show Platform;

import '../../../core/storage/local_owner.dart';
import '../application/coach_catalog.dart';
import '../application/coach_dev.dart';
import '../application/coach_guide.dart';
import '../application/coach_history.dart';
import '../application/coach_speech.dart';
import '../application/live_coach_controller.dart';
import '../application/coach_telemetry.dart';
import '../engine/pose_recording.dart';
import 'camera_setup_scene.dart';
import 'coach_debug_panel.dart';
import '../engine/cue_manager.dart';
import '../engine/movement_analyzer.dart';
import '../engine/movement_spec.dart';
import '../platform/pose_stream.dart';
import 'coach_result_screen.dart';
import 'coach_stage.dart';
import 'package:breathe_flow/evenly/widgets/word_text.dart';

/// Motor ipucu anahtarını ekrandaki/sesli metne çevirir.
String cueText(Cue c) => switch (c) {
      Cue(kind: CueKind.rep) => c.args.join(),
      // "Harika! <sonraki adım>": arg, yönerge anahtarıdır (ör. guide.hipsDown).
      Cue(key: 'reached') => 'ev.cue.reached'.tr(args: [c.args.isEmpty ? '' : 'ev.cue.${c.args.first}'.tr()]),
      _ => 'ev.cue.${c.key}'.tr(args: c.args.isEmpty ? null : c.args),
    };

/// Uzaktan okunacak kısa hâl: uzun ipucunun yalnız yapılacak iş cümlesi.
String cueAction(Cue c) => c.key == 'personChanged' ? cueText(c).split('. ').last : cueText(c);

/// Kamera iznini ister; reddedilirse [CameraDeniedScreen] açılır. [body] ve
/// [skip]: kameranın koçtan başka bir iş için istendiği yerlerin metinleri.
Future<bool> ensureCameraPermission(BuildContext context, {String body = 'ev.live.permissionBody', String skip = 'ev.live.noCamera'}) async {
  var status = await Permission.camera.status;
  if (!status.isGranted) {
    status = await Permission.camera.request();
    // Yalnız koçun izni ölçülür; fotoğraf çekimi bu sayıya karışmaz.
    if (body == 'ev.live.permissionBody') {
      CoachTelemetry.event('coach_permission', {
        'result': status.isGranted ? 'granted' : (status.isPermanentlyDenied ? 'blocked' : 'denied'),
      });
    }
  }
  if (status.isGranted) return context.mounted;
  if (!context.mounted) return false;
  return await Navigator.of(context).push<bool>(EvPageRoute(fullscreenDialog: true, builder: (_) => CameraDeniedScreen(body: body, skip: skip))) ?? false;
}

/// Kamera izni kapalıyken: neden gerektiği, nasıl açılacağı ve kamerasız yol.
/// Ayarlardan dönünce izin yeniden okunur; açıldıysa akış kaldığı yerden sürer.
class CameraDeniedScreen extends StatefulWidget {
  final String body;
  final String skip;
  const CameraDeniedScreen({super.key, this.body = 'ev.live.permissionBody', this.skip = 'ev.live.noCamera'});

  @override
  State<CameraDeniedScreen> createState() => _CameraDeniedScreenState();
}

class _CameraDeniedScreenState extends State<CameraDeniedScreen> with WidgetsBindingObserver {
  bool _blocked = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _check();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed) _check();
  }

  void _use(PermissionStatus s) {
    if (!mounted) return;
    if (s.isGranted) {
      if (ModalRoute.of(context)?.isCurrent ?? false) Navigator.of(context).pop(true);
      return;
    }
    setState(() => _blocked = s.isPermanentlyDenied || s.isRestricted);
  }

  Future<void> _check() async {
    try {
      _use(await Permission.camera.status);
    } catch (_) {}
  }

  Future<void> _ask() async {
    if (_busy) return;
    _busy = true;
    try {
      _use(await Permission.camera.request());
    } finally {
      _busy = false;
    }
  }

  @override
  Widget build(BuildContext context) => EvPage(
    title: '',
    bottom: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _blocked
            ? EvButton('ev.live.openSettings'.tr(), icon: Icons.settings_outlined, onPressed: openAppSettings)
            : EvButton('ev.live.permissionButton'.tr(), icon: Icons.videocam_rounded, onPressed: _ask),
        const SizedBox(height: 4),
        EvTextButton(widget.skip.tr(), onPressed: () => Navigator.of(context).pop(false)),
      ],
    ),
    child: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(28, 8, 28, 24),
        child: Column(
          children: [
            const Icon(Icons.videocam_off_outlined, size: 64, color: GlassColors.amber),
            const SizedBox(height: 22),
            WordText('ev.live.permissionTitle'.tr(), style: GlassType.hero, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Text(widget.body.tr(), style: GlassType.body.copyWith(fontSize: 16), textAlign: TextAlign.center),
            if (_blocked) ...[
              const SizedBox(height: 16),
              Text('ev.live.permissionHow'.tr(), style: GlassType.strong(15).copyWith(color: GlassColors.amber), textAlign: TextAlign.center),
            ],
          ],
        ),
      ),
    ),
  );
}

// ─────────────────────────── kurulum ───────────────────────────

/// Kamera açılmadan önce: telefon yerleşimi, açı ve izin.
class CoachSetupScreen extends StatelessWidget {
  final Exercise exercise;
  final MovementSpec spec;
  final bool beta;

  /// Kamera koçu hak oturumu (bkz. CoachAccess); null ise hak harcanmaz.
  final String? creditSessionId;
  const CoachSetupScreen({super.key, required this.exercise, required this.spec, this.beta = true, this.creditSessionId});

  Future<void> _open(BuildContext context) async {
    if (!await ensureCameraPermission(context) || !context.mounted) return;
    await Navigator.of(context).pushReplacement(
        EvPageRoute(builder: (_) => LiveCoachScreen(exercise: exercise, spec: spec, beta: beta, creditSessionId: creditSessionId)));
  }

  @override
  Widget build(BuildContext context) {
    final lang = evLang(context);
    final side = spec.view == CameraView.side;
    final access = creditSessionId == null ? null : context.watch<CoachAccess>();
    final premium = context.watch<EvenlyAccess>().isPremium;
    return EvPage(
      title: 'ev.live.title'.tr(),
      behindBar: true,
      // Gizlilik satırı kaydırmaya bağlı değil: düğmenin üstünde hep tam okunur.
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('ev.coach.privacyShort'.tr(), style: GlassType.soft.copyWith(color: EvenlyColors.text)),
          const SizedBox(height: 10),
          EvButton('ev.live.setupStart'.tr(), icon: Icons.videocam_rounded, onPressed: () => _open(context)),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final short = box.maxHeight < 620;
          final setup = CameraSetup.of(exercise);
          final top = MediaQuery.paddingOf(context).top + EvPage.barHeight;
          return ListView(
            padding: EdgeInsets.only(top: top, bottom: 28),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: GlassSpace.page),
                child: CameraSetupScene(setup, maxHeight: box.maxHeight * 0.4),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(GlassSpace.page, short ? 10 : 16, GlassSpace.page, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(exercise.name.of(lang), style: GlassType.strong(16).copyWith(color: GlassColors.amber)),
                    const SizedBox(height: 2),
                    Text((side ? 'ev.view.side' : 'ev.view.front').tr(), style: GlassType.hero),
                    const SizedBox(height: 4),
                    Text('ev.cue.${spec.startCue}'.tr(), style: GlassType.body),
                    SizedBox(height: short ? 14 : 22),
                    _SetupStep(Icons.straighten_rounded, 'ev.live.setupDistance'.tr(), 'ev.live.setupDistanceSub'.tr()),
                    _SetupStep(Icons.stay_current_portrait_rounded, (setup == CameraSetup.floor ? 'ev.live.setupPhoneFloor' : 'ev.live.setupPhone').tr(), 'ev.live.setupPhoneSub'.tr()),
                    _SetupStep(Icons.wb_sunny_outlined, 'ev.live.setupLight'.tr(), 'ev.live.setupLightSub'.tr()),
                    const SizedBox(height: 8),
                    // Kameranın bu harekette gerçekte ölçtükleri (abartmadan).
                    Text('ev.coach.measuresTitle'.tr(), style: GlassType.strong(15)),
                    const SizedBox(height: 4),
                    Text([for (final m in coachMeasures(spec)) 'ev.coach.measures.$m'.tr()].join(' · '), style: GlassType.soft),
                    if (access != null && !premium) ...[
                      const SizedBox(height: 10),
                      Text(coachMovesText(access, false), style: GlassType.strong(13).copyWith(color: GlassColors.mintText)),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Kurulumun bir adımı: simge, yapılacak iş, kısa açıklama.
class _SetupStep extends StatelessWidget {
  final IconData icon;
  final String title;
  final String sub;
  const _SetupStep(this.icon, this.title, this.sub);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Row(
      children: [
        Icon(icon, size: 28, color: GlassColors.mintText),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [Text(title, style: GlassType.strong(16)), Text(sub, style: GlassType.soft)],
          ),
        ),
      ],
    ),
  );
}

// ─────────────────────────── canlı ekran ───────────────────────────

class LiveCoachScreen extends StatefulWidget {
  final Exercise exercise;
  final MovementSpec spec;
  final bool beta;
  final PoseSource? source;

  /// Kamera koçu hak oturumu: kamera kişiyi ilk kez takip edince bir kez harcanır.
  final String? creditSessionId;
  const LiveCoachScreen({super.key, required this.exercise, required this.spec, this.beta = true, this.source, this.creditSessionId});

  @override
  State<LiveCoachScreen> createState() => _LiveCoachScreenState();
}

class _LiveCoachScreenState extends State<LiveCoachScreen> with WidgetsBindingObserver {
  late final LiveCoachController c;
  final voice = EvenlyVoice();
  late final CoachSpeech speech;
  final dev = CoachDevSettings.instance;
  final _clock = Stopwatch()..start();
  Timer? _speechPump;
  FileRecording? _recording;
  bool _front = true;
  bool _showDebug = false;

  /// Gerçek cihazda native önizleme; testlerde enjekte edilen sahte kaynak.
  bool get _native => widget.source == null;

  /// Reçetedeki planlanan tekrar (kamera sayımından AYRI tutulur).
  int? get _plannedReps => widget.exercise.dosage.type == DosageType.reps ? widget.exercise.dosage.amount : null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    speech = CoachSpeech((text, {required interrupt}) => voice.say(text, interrupt: interrupt));
    _showDebug = dev.effectiveDebug;
    final d = widget.exercise.dosage;
    c = LiveCoachController(
      spec: widget.spec,
      source: widget.source ?? MethodChannelPoseSource(),
      // "Güzel. Yavaşça indir" yalnız ilk iki tekrarda: yolu gösterir, sonra susar.
      onSpeak: (cue) => cue.key == 'reached' && (c.output?.reps ?? 0) >= 2 ? null : speech.speak(cue, cueText(cue), _clock.elapsedMilliseconds),
      prescribedRepMs: d.type == DosageType.reps ? d.secondsPerRep * 1000 : null,
      // Süreli harekette tutma hedefi (seans oynatıcısındaki gibi); verilmezse
      // tutma göstergesi ve sayaç ilerlemiyordu (cihaz testi 2026-12-12, plank).
      targetHoldMs: d.type == DosageType.time ? d.amount * 1000 : null,
      model: dev.effectiveModel,
      debug: _showDebug,
    );
    c.addListener(_claimOnTracking);
    _speechPump = Timer.periodic(const Duration(milliseconds: 200), (_) => speech.pump(_clock.elapsedMilliseconds));
    WakelockPlus.enable().catchError((_) {});
    CoachTelemetry.event('coach_screen_open', {'exercise': widget.spec.id});
    if (dev.effectiveRecord && _native) _openRecording();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      voice.init(evLang(context));
      // Native önizlemede kamera, görünüm oluşturulunca başlatılır (CoachCameraLayer.onCreated).
      if (!_native) c.start(front: _front);
    });
  }

  /// Koç sekmesi denemesi: tek hareket denemesi hakkı (tam seans hakkından
  /// ayrı) ilk sayılan tekrarda ya da yeterli tutuşta bir kez düşer. İzin,
  /// kalibrasyon, algılama hatası ya da yalnız görünmek hak harcamaz.
  void _claimOnTracking() {
    final sid = widget.creditSessionId;
    final out = c.output;
    if (sid == null || out == null || out.state != CoachState.active) return;
    if (!FreeTier.coachUseQualifies(reps: out.reps, heldMs: out.heldMs, doneSides: out.doneSides.length)) return;
    c.removeListener(_claimOnTracking);
    if (!mounted) return;
    context.read<CoachAccess>().claimMove(sid, isPremium: context.read<EvenlyAccess>().isPremium);
  }

  Future<void> _openRecording() async {
    try {
      final d = widget.exercise.dosage;
      final r = await CoachRecordingStore.open(PoseRecordingHeader(
        exerciseId: widget.exercise.id,
        specId: widget.spec.id,
        provider: c.model.provider,
        model: c.model.model,
        platform: Platform.operatingSystem,
        frontCamera: _front,
        startedAt: DateTime.now(),
        prescribedRepMs: d.type == DosageType.reps ? d.secondsPerRep * 1000 : null,
        targetHoldMs: d.type == DosageType.time ? d.amount * 1000 : null,
      ));
      if (!mounted) {
        await r.close(null);
        return;
      }
      _recording = r;
      c.recorder = r.sink;
    } catch (e) {
      if (kDebugMode) debugPrint('coach recording: $e');
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    // Arka plana geçince kamera serbest bırakılır ve yarım tekrar bırakılır;
    // dönünce aynı ayarlarla yeniden açılır.
    if (s == AppLifecycleState.paused || s == AppLifecycleState.hidden) {
      c.suspend();
      speech.reset();
      voice.stop();
    } else if (s == AppLifecycleState.resumed) {
      c.resumeFromBackground(front: _front);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    WakelockPlus.disable().catchError((_) {});
    _speechPump?.cancel();
    voice.stop();
    _recording?.close(c.result);
    c.dispose();
    super.dispose();
  }

  Future<void> _closeRecording(MovementSummary s) async {
    final r = _recording;
    if (r == null) return;
    _recording = null;
    c.recorder = null;
    int? truth;
    if (mounted) truth = await askTruthReps(context, s.reps);
    await r.close(s, truthReps: truth);
  }

  /// Ekran açıldığında telefondaki kişi; hesap değişirse sonuç kimseye yazılmaz.
  final int _epoch = LocalOwner.epoch.value;
  bool get _mine => _epoch == LocalOwner.epoch.value;

  Future<void> _finish() async {
    final s = await c.finish();
    await voice.stop();
    await _closeRecording(s);
    if (!mounted || !_mine) return;
    if (s.activeMs > 0) {
      context.read<CoachHistory>().add(CoachSessionRecord.fromSummary(widget.exercise.id, s, beta: widget.beta, plannedReps: _plannedReps));
    }
    await Navigator.of(context).pushReplacement(EvPageRoute(builder: (_) => CoachResultScreen(exercise: widget.exercise, spec: widget.spec, summary: s, beta: widget.beta)));
  }

  /// Kamerasız devam: kamera kapanır, yalnız gerçekten ölçülen kısım saklanır.
  Future<void> _continueWithoutCamera() async {
    final s = await c.finish();
    await voice.stop();
    await _closeRecording(s);
    if (!mounted || !_mine) return;
    if (s.activeMs > 0 && s.reps > 0) {
      context.read<CoachHistory>().add(CoachSessionRecord.fromSummary(widget.exercise.id, s, beta: widget.beta, plannedReps: _plannedReps));
    }
    Navigator.of(context).maybePop();
  }

  Future<void> _switchCamera() {
    _front = !_front;
    return _restart();
  }

  Future<void> _restart() async {
    await c.source.stop();
    c.phase = LiveCoachPhase.idle;
    await c.start(front: _front);
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: EvenlyTheme.dark,
      child: Scaffold(backgroundColor: coachDark, body: ListenableBuilder(listenable: c, builder: (context, _) => _stage(context))),
    );
  }

  /// Seans oynatıcısıyla aynı düzen: üstte sayaç ve tek komut, ortada boş bırakılan
  /// kamera, altta kontrol paneli. Kameranın üstüne yönlendirme binmez.
  Widget _stage(BuildContext context) {
    final size = MediaQuery.sizeOf(context), pad = MediaQuery.paddingOf(context);
    final tall = size.height >= 760;
    const bar = 48.0;
    final number = tall ? (size.height * 0.125).clamp(92.0, 118.0) : 84.0;
    final command = tall ? (size.height * 0.085).clamp(62.0, 80.0) : 0.0;
    final strip = pad.top + bar + number + command + CoachMeter.height;
    final bottom = SessionPlayerView.panelBottom(context), panel = SessionPlayerView.panelHeight(context);
    final state = _stateOf(c);
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          top: strip,
          bottom: bottom + panel + 8,
          child: LayoutBuilder(
            builder:
                (context, box) => Center(
                  child: SizedBox(
                    width: math.min(box.maxWidth, box.maxHeight * 0.75 * 1.12),
                    height: box.maxHeight,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CoachLight(
                          color: coachLightOf(state),
                          child: ClipRect(child: CoachCameraLayer(c: c, native: _native, onCreated: () => c.start(front: _front), onRetry: _restart)),
                        ),
                        if (_showDebug)
                          Positioned(left: 8, right: 8, top: 8, bottom: 8, child: IgnorePointer(child: CoachDebugPanel(c: c)))
                        else
                          Positioned(left: 8, top: 8, child: CoachModelBadge(c: c)),
                        if (c.phase != LiveCoachPhase.error)
                          Positioned(
                            right: 14,
                            bottom: 14,
                            child: CoachStatePill(text: 'ev.live.${state.name}'.tr(), color: coachLightOf(state) ?? GlassColors.textSoft),
                          ),
                        if (c.cameraInterrupted || c.suspended) const Center(child: _InterruptedNote()),
                      ],
                    ),
                  ),
                ),
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: strip,
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.15,
            child: Padding(
              padding: EdgeInsets.only(top: pad.top),
              child: Column(
                children: [
                  SizedBox(
                    height: bar,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Row(
                        children: [
                          _barIcon(Icons.close_rounded, 'ev.common.close'.tr(), () => Navigator.maybePop(context)),
                          const Spacer(),
                          if (_recording != null) const CoachStatePill(text: 'REC', color: Color(0xFFE8705A)),
                          if (dev.enabled)
                            _barIcon(
                              Icons.bug_report_outlined,
                              'Debug',
                              () => setState(() {
                                _showDebug = !_showDebug;
                                c.setDebug(_showDebug);
                              }),
                            ),
                          _barIcon(Icons.cameraswitch_rounded, 'ev.live.switchCamera'.tr(), _switchCamera),
                        ],
                      ),
                    ),
                  ),
                  Expanded(child: _strip(context, state, tall: tall, number: number)),
                  CoachMeter(
                    value: state == CoachState.calibrating ? (c.output?.calibrationProgress ?? 0) : (_guideOf(state)?.progress ?? 0),
                    color: state == CoachState.calibrating ? GlassColors.amber : GlassColors.mint,
                  ),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          left: 12,
          right: 12,
          bottom: bottom,
          height: panel,
          child: PlayerPanel(
            onPause: c.togglePause,
            paused: c.paused,
            left: PlayerAction.sound(
              on: voice.enabled,
              onTap: () {
                setState(() => voice.enabled = !voice.enabled);
                if (!voice.enabled) voice.stop();
              },
            ),
            right: PlayerAction('ev.live.finish'.tr(), _finish),
          ),
        ),
        if (c.needsHelp && !c.paused && c.phase != LiveCoachPhase.error)
          Positioned(
            left: 12,
            right: 12,
            bottom: bottom,
            child: CoachHelpCard(onReposition: c.dismissHelp, onRecalibrate: c.recalibrate, onNoCamera: _continueWithoutCamera),
          ),
      ],
    );
  }

  Widget _barIcon(IconData i, String tip, VoidCallback onTap) =>
      IconButton(tooltip: tip, onPressed: onTap, icon: Icon(i, size: 26, color: EvenlyColors.text));

  GuideStep? _guideOf(CoachState s) => s == CoachState.active ? c.guide : null;

  /// Tek komut: konum sorunu, hazırlık ya da sıradaki adım. Uzun cümlenin yalnız
  /// yapılacak iş kısmı yazılır; tamamı sesle söylenir.
  String _commandOf(CoachState state) {
    if (c.phase == LiveCoachPhase.error || c.stalled) return 'ev.live.cameraError'.tr();
    if (c.textureId == null && _native) return 'ev.live.starting'.tr();
    final guide = _guideOf(state);
    if (guide != null) return 'ev.cue.${guide.key}'.tr();
    if (state == CoachState.paused) return 'ev.live.paused'.tr();
    if (state == CoachState.calibrating) return 'ev.cue.${c.spec.startCue}'.tr();
    final show = c.output?.show;
    if (show != null && show.kind != CueKind.rep) return cueAction(show);
    if (state == CoachState.lost) return 'ev.cue.issue.notVisible'.tr();
    if (state == CoachState.active) {
      final weak = c.framesReceived > 30 && c.framesWithPose / c.framesReceived < 0.6;
      return weak ? 'ev.live.lowConfidence'.tr() : widget.exercise.cue.of(evLang(context));
    }
    return (c.spec.view == CameraView.side ? 'ev.view.side' : 'ev.view.front').tr();
  }

  Widget _strip(BuildContext context, CoachState state, {required bool tall, required double number}) {
    final out = c.output, d = widget.exercise.dosage;
    final hold = c.spec.pattern is HoldPattern;
    final target = hold == (d.type == DosageType.time) ? d.amount : null;
    final count = PlayerNumber(
      '${hold ? (out?.heldMs ?? 0) ~/ 1000 : (out?.reps ?? 0)}',
      number,
      unit: target != null ? '/ $target' : (hold ? playerSecondsUnit() : null),
      color: state == CoachState.paused ? GlassColors.textSoft : EvenlyColors.text,
    );
    final warning = coachWarningOf(c);
    final say = CoachCommand(
      warning == null ? _commandOf(state) : cueAction(warning),
      guide: warning == null ? _guideOf(state) : null,
      warning: warning != null,
      lines: tall ? 2 : 4,
    );
    final about = CoachAbout(
      status: null,
      name: widget.exercise.name.of(evLang(context)),
      set: (hold ? 'ev.live.held' : 'ev.live.reps').tr(),
      sides: _guideOf(state)?.sides,
    );
    if (!tall) {
      return Row(
        children: [
          const SizedBox(width: 14),
          Flexible(flex: 4, child: Align(alignment: Alignment.centerLeft, child: count)),
          const SizedBox(width: 8),
          Expanded(flex: 6, child: say),
        ],
      );
    }
    return Column(
      children: [
        SizedBox(
          height: number,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              children: [
                Flexible(flex: 6, child: Align(alignment: Alignment.centerLeft, child: count)),
                const SizedBox(width: 14),
                Expanded(flex: 5, child: about),
              ],
            ),
          ),
        ),
        Expanded(child: say),
      ],
    );
  }
}

class CoachCameraLayer extends StatelessWidget {
  final LiveCoachController c;
  final bool native;
  final VoidCallback onCreated;

  /// Kamera açılamazsa gösterilen "Yeniden dene"; verilmezse yalnız açıklama yazar.
  final VoidCallback? onRetry;
  const CoachCameraLayer({super.key, required this.c, required this.native, required this.onCreated, this.onRetry});

  static const viewType = 'com.breathflow.app/evenly_pose_preview';

  @override
  Widget build(BuildContext context) {
    // Önizleme ve iskelet native görünümde çizilir (CameraX PreviewView + ML Kit
    // örneğinin GraphicOverlay'i): yön, ön kamera aynası ve kırpma orada çözülür.
    return Stack(fit: StackFit.expand, children: [
      if (native && defaultTargetPlatform == TargetPlatform.iOS)
        // iOS köprüsü: ios/Runner/Evenly/EvenlyPoseCamera.swift (cihazda henüz denenmedi)
        UiKitView(
          viewType: viewType,
          layoutDirection: Directionality.of(context),
          creationParamsCodec: const StandardMessageCodec(),
          onPlatformViewCreated: (_) => onCreated(),
        )
      else if (native)
        AndroidView(
          viewType: viewType,
          layoutDirection: Directionality.of(context),
          creationParamsCodec: const StandardMessageCodec(),
          onPlatformViewCreated: (_) => onCreated(),
        )
      else
        const ColoredBox(color: Colors.black),
      if (c.phase == LiveCoachPhase.error)
        ColoredBox(
          color: const Color(0xFF14211A),
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.videocam_off_outlined, size: 48, color: GlassColors.amber),
                const SizedBox(height: 14),
                Text('ev.live.cameraErrorHint'.tr(), style: GlassType.strong(17).copyWith(height: 1.35), textAlign: TextAlign.center),
                if (onRetry != null) ...[
                  const SizedBox(height: 18),
                  EvButton('ev.live.retry'.tr(), icon: Icons.refresh_rounded, kind: EvButtonKind.secondary, expand: false, onPressed: onRetry),
                ],
              ]),
            ),
          ),
        )
      else if (c.textureId == null)
        Center(child: Text('ev.live.starting'.tr(), style: GlassType.strong(18).copyWith(color: GlassColors.textSoft))),
    ]);
  }
}

/// Aktif takipte gösterilecek form/güvenlik uyarısı (yoksa null).
Cue? coachWarningOf(LiveCoachController c) {
  final show = c.output?.show;
  if (_stateOf(c) != CoachState.active || c.guide == null || show == null) return null;
  return show.kind == CueKind.form || show.kind == CueKind.safety ? show : null;
}

CoachState _stateOf(LiveCoachController c) => c.paused ? CoachState.paused : (c.output?.state ?? CoachState.searching);

/// Ölçek yardımcıları (test ve önizleme için dışa açık).
double uprightAspect(int w, int h, int rotation) => ((rotation ~/ 90) % 2 == 1) ? h / w : w / h;
double clamp01(double v) => math.min(1, math.max(0, v));

class _InterruptedNote extends StatelessWidget {
  const _InterruptedNote();
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.all(20),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: const Color(0xE60A1410), borderRadius: BorderRadius.circular(22)),
        child: Text('ev.live.cameraInterrupted'.tr(), style: GlassType.strong(18).copyWith(height: 1.3), textAlign: TextAlign.center),
      );
}

/// Algılama uzun süre yetersiz kalınca gösterilen seçenekler (kontrol panelinin yerinde).
class CoachHelpCard extends StatelessWidget {
  final VoidCallback onReposition;
  final VoidCallback onRecalibrate;
  final VoidCallback onNoCamera;
  const CoachHelpCard({super.key, required this.onReposition, required this.onRecalibrate, required this.onNoCamera});

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: evPanelDecoration,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text('ev.live.helpTitle'.tr(), style: GlassType.cardTitle, textAlign: TextAlign.center),
            const SizedBox(height: 14),
            EvButton('ev.live.helpReposition'.tr(), onPressed: onReposition),
            const SizedBox(height: 6),
            EvButton('ev.live.helpRecalibrate'.tr(), kind: EvButtonKind.secondary, onPressed: onRecalibrate),
            EvTextButton('ev.live.helpNoCamera'.tr(), onPressed: onNoCamera),
          ]),
        ),
      );
}

/// Geliştirici kaydı: test edenin saydığı gerçek tekrar (boş bırakılabilir).
Future<int?> askTruthReps(BuildContext context, int counted) async {
  final ctrl = TextEditingController(text: '$counted');
  final v = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Gerçek tekrar sayısı (test)'),
      content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Kamera $counted saydı. Senin saydığın tekrar? Kayda doğruluk ölçümü için yazılır.'),
        TextField(controller: ctrl, keyboardType: TextInputType.number, autofocus: true),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Atla')),
        TextButton(onPressed: () => Navigator.pop(ctx, ctrl.text), child: const Text('Kaydet')),
      ],
    ),
  );
  return v == null ? null : int.tryParse(v.trim());
}
