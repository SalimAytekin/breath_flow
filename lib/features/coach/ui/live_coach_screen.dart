import 'dart:math' as math;

import 'package:breathe_flow/evenly/access/free_tier.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../../body/application/evenly_voice.dart';
import '../../body/domain/body_models.dart';
import '../../body/application/body_state.dart' show CoachAccess;
import '../../../evenly/access/evenly_access.dart';
import 'dart:async';
import 'dart:io' show Platform;

import '../application/coach_catalog.dart';
import '../application/coach_dev.dart';
import '../application/coach_guide.dart';
import '../application/coach_history.dart';
import '../application/coach_speech.dart';
import '../application/live_coach_controller.dart';
import '../application/coach_telemetry.dart';
import '../engine/pose_recording.dart';
import 'coach_debug_panel.dart';
import '../engine/cue_manager.dart';
import '../engine/movement_analyzer.dart';
import '../engine/movement_spec.dart';
import '../platform/pose_stream.dart';
import 'coach_result_screen.dart';

/// Motor ipucu anahtarını ekrandaki/sesli metne çevirir.
String cueText(Cue c) => switch (c) {
      Cue(kind: CueKind.rep) => c.args.join(),
      // "Harika! <sonraki adım>": arg, yönerge anahtarıdır (ör. guide.hipsDown).
      Cue(key: 'reached') => 'ev.cue.reached'.tr(args: [c.args.isEmpty ? '' : 'ev.cue.${c.args.first}'.tr()]),
      _ => 'ev.cue.${c.key}'.tr(args: c.args.isEmpty ? null : c.args),
    };

/// Kamera iznini ister; reddedilirse açıklama (gerekirse ayarlara git) gösterir.
Future<bool> ensureCameraPermission(BuildContext context) async {
  var status = await Permission.camera.status;
  if (!status.isGranted) {
    status = await Permission.camera.request();
    CoachTelemetry.event('coach_permission', {
      'result': status.isGranted ? 'granted' : (status.isPermanentlyDenied ? 'blocked' : 'denied'),
    });
  }
  if (!context.mounted) return false;
  if (!status.isGranted) {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: EvenlyColors.surface,
        title: Text('ev.live.permissionTitle'.tr(), style: EvenlyText.heading),
        content: Text('ev.live.permissionBody'.tr(), style: EvenlyText.body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text('ev.common.cancel'.tr())),
          if (status.isPermanentlyDenied)
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                openAppSettings();
              },
              child: Text('ev.live.openSettings'.tr()),
            ),
        ],
      ),
    );
    return false;
  }
  return true;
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
        MaterialPageRoute(builder: (_) => LiveCoachScreen(exercise: exercise, spec: spec, beta: beta, creditSessionId: creditSessionId)));
  }

  @override
  Widget build(BuildContext context) {
    final lang = evLang(context);
    final view = spec.view == CameraView.side ? 'side' : 'front';
    return EvPage(
      title: 'ev.live.title'.tr(),
      glow: EvenlyColors.coach,
      bottom: EvButton('ev.live.setupStart'.tr(), kind: EvButtonKind.coach, icon: Icons.videocam_rounded, onPressed: () => _open(context)),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 8, EvenlySpace.page, 24),
        children: [
          Text(exercise.name.of(lang), style: EvenlyText.title),
          const SizedBox(height: 18),
          EvCard(
            child: Row(children: [
              Icon(view == 'side' ? Icons.switch_account_rounded : Icons.person_rounded, color: EvenlyColors.coach, size: 32),
              const SizedBox(width: 14),
              Expanded(child: Text('ev.view.$view'.tr(), style: EvenlyText.subheading)),
            ]),
          ),
          const SizedBox(height: 18),
          Text('ev.live.setupTitle'.tr(), style: EvenlyText.heading),
          const SizedBox(height: 10),
          for (final (i, k) in const ['setup1', 'setup2', 'setup3'].indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                CircleAvatar(radius: 13, backgroundColor: EvenlyColors.surfaceHigh, child: Text('${i + 1}', style: EvenlyText.small.copyWith(color: EvenlyColors.coach))),
                const SizedBox(width: 12),
                Expanded(child: Text('ev.live.$k'.tr(), style: EvenlyText.body)),
              ]),
            ),
          const SizedBox(height: 8),
          Text('ev.cue.${spec.startCue}'.tr(), style: EvenlyText.bodyStrong),
          const SizedBox(height: 18),
          // Kameranın bu harekette gerçekte ölçtükleri (abartmadan).
          Text('ev.coach.measuresTitle'.tr(), style: EvenlyText.heading),
          const SizedBox(height: 8),
          for (final m in coachMeasures(spec))
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: EvMeta(m == 'formBeta' ? Icons.info_outline_rounded : Icons.check_rounded, 'ev.coach.measures.$m'.tr(), color: EvenlyColors.textBody),
            ),
          const SizedBox(height: 18),
          EvMeta(Icons.lock_outline_rounded, 'ev.coach.privacyShort'.tr(), color: EvenlyColors.textBody),
        ],
      ),
    );
  }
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
      onSpeak: (cue) => speech.speak(cue, cueText(cue), _clock.elapsedMilliseconds),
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

  Future<void> _finish() async {
    final s = await c.finish();
    await voice.stop();
    await _closeRecording(s);
    if (!mounted) return;
    if (s.activeMs > 0) {
      context.read<CoachHistory>().add(CoachSessionRecord.fromSummary(widget.exercise.id, s, beta: widget.beta, plannedReps: _plannedReps));
    }
    await Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => CoachResultScreen(exercise: widget.exercise, spec: widget.spec, summary: s, beta: widget.beta)));
  }

  /// Kamerasız devam: kamera kapanır, yalnız gerçekten ölçülen kısım saklanır.
  Future<void> _continueWithoutCamera() async {
    final s = await c.finish();
    await voice.stop();
    await _closeRecording(s);
    if (!mounted) return;
    if (s.activeMs > 0 && s.reps > 0) {
      context.read<CoachHistory>().add(CoachSessionRecord.fromSummary(widget.exercise.id, s, beta: widget.beta, plannedReps: _plannedReps));
    }
    Navigator.of(context).maybePop();
  }

  Future<void> _switchCamera() async {
    _front = !_front;
    await c.source.stop();
    c.phase = LiveCoachPhase.idle;
    await c.start(front: _front);
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: EvenlyTheme.dark,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: ListenableBuilder(
          listenable: c,
          // Kameranın üstüne yazı konmaz (cihaz testi 2026-12-06: panel yüzü kapatıyordu):
          // üstte kontroller, ortada yalnız görüntü, altta yönlendirme + sayaç.
          builder: (context, _) => SafeArea(
            // Üstteki küçük kontroller görüntünün köşelerine biner (ayrı şerit kamerayı
            // küçültüyordu); yönerge ve sayaç kompakt alt panelde.
            child: Column(children: [
              Expanded(
                child: Stack(fit: StackFit.expand, children: [
                  ClipRect(child: CoachCameraLayer(c: c, native: _native, onCreated: () => c.start(front: _front))),
                  Align(
                    alignment: Alignment.topCenter,
                    child: _TopBar(
                      c: c,
                      beta: widget.beta,
                      onClose: () => Navigator.maybePop(context),
                      onSwitch: _switchCamera,
                      onDebug: dev.enabled
                          ? () => setState(() {
                                _showDebug = !_showDebug;
                                c.setDebug(_showDebug);
                              })
                          : null,
                      recording: _recording != null,
                    ),
                  ),
                  if (_showDebug) Positioned(left: 8, right: 8, top: 72, bottom: 8, child: IgnorePointer(child: CoachDebugPanel(c: c))),
                  if (c.cameraInterrupted || c.suspended) const Center(child: _InterruptedNote()),
                  if (c.needsHelp && !c.paused)
                    Align(
                      alignment: Alignment.center,
                      child: CoachHelpCard(onReposition: c.dismissHelp, onRecalibrate: c.recalibrate, onNoCamera: _continueWithoutCamera),
                    ),
                  // Form uyarıları görüntünün alt kenarına biner: sürekli görünmedikleri için
                  // panelde onlara ayrılmış boş bir şerit kamerayı küçültüyordu.
                  Align(alignment: Alignment.bottomCenter, child: CoachWarningBadge(warning: coachWarningOf(c))),
                ]),
              ),
              _BottomPanel(c: c, exercise: widget.exercise, onFinish: _finish),
            ]),
          ),
        ),
      ),
    );
  }
}

class CoachCameraLayer extends StatelessWidget {
  final LiveCoachController c;
  final bool native;
  final VoidCallback onCreated;
  const CoachCameraLayer({super.key, required this.c, required this.native, required this.onCreated});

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
          color: Colors.black,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Text('ev.live.cameraError'.tr(), style: EvenlyText.heading, textAlign: TextAlign.center),
            ),
          ),
        )
      else if (c.textureId == null)
        Center(child: Text('ev.live.starting'.tr(), style: EvenlyText.body)),
    ]);
  }
}

/// Aktif takipte gösterilecek form/güvenlik uyarısı (yoksa null).
Cue? coachWarningOf(LiveCoachController c) {
  final show = c.output?.show;
  if (_stateOf(c) != CoachState.active || c.guide == null || show == null) return null;
  return show.kind == CueKind.form || show.kind == CueKind.safety ? show : null;
}

class CoachWarningBadge extends StatelessWidget {
  final Cue? warning;
  const CoachWarningBadge({super.key, required this.warning});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
        child: AnimatedOpacity(
          opacity: warning == null ? 0 : 1,
          duration: const Duration(milliseconds: 150),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: EvenlyColors.breath.withValues(alpha: 0.8)),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.error_outline_rounded, color: EvenlyColors.breath, size: 18),
              const SizedBox(width: 6),
              Flexible(
                child: Text(warning == null ? '' : cueText(warning!),
                    style: EvenlyText.bodyStrong.copyWith(color: EvenlyColors.breath), maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
              ),
            ]),
          ),
        ),
      );
}

CoachState _stateOf(LiveCoachController c) => c.paused ? CoachState.paused : (c.output?.state ?? CoachState.searching);

class _TopBar extends StatelessWidget {
  final LiveCoachController c;
  final bool beta;
  final VoidCallback onClose;
  final VoidCallback onSwitch;
  final VoidCallback? onDebug;
  final bool recording;
  const _TopBar({required this.c, required this.beta, required this.onClose, required this.onSwitch, this.onDebug, this.recording = false});

  @override
  Widget build(BuildContext context) {
    final state = _stateOf(c);
    final stateColor = switch (state) {
      CoachState.active => EvenlyColors.move,
      CoachState.calibrating => EvenlyColors.coach,
      CoachState.lost || CoachState.searching => EvenlyColors.danger,
      _ => EvenlyColors.breath,
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        CoachRound(icon: Icons.close_rounded, onTap: onClose, label: 'ev.common.close'.tr()),
        const SizedBox(width: 8),
        Expanded(
          child: Wrap(spacing: 6, runSpacing: 6, children: [
            CoachPill(text: 'ev.live.${state.name}'.tr(), color: stateColor),
            if (recording) const CoachPill(text: 'REC', color: EvenlyColors.danger),
          ]),
        ),
        if (onDebug != null) ...[
          CoachRound(icon: Icons.bug_report_outlined, onTap: onDebug!, label: 'Debug'),
          const SizedBox(width: 8),
        ],
        CoachRound(icon: Icons.cameraswitch_rounded, onTap: onSwitch, label: 'ev.live.switchCamera'.tr()),
      ]),
    );
  }
}

/// Kameranın altındaki alan. YÜKSEKLİĞİ SABİTTİR: içerik değişince kamera
/// alanı büyüyüp küçülmez (cihaz testi 2026-12-06). Sırayla: uyarı satırı
/// (her zaman yer ayrılır), yönerge/mesaj alanı, sayaç ve kontroller.
class _BottomPanel extends StatelessWidget {
  final LiveCoachController c;
  final Exercise exercise;
  final VoidCallback onFinish;
  const _BottomPanel({required this.c, required this.exercise, required this.onFinish});

  static const double guideH = 122; // cihaz testi: 150 ile yazının altında boşluk kalıyordu
  static const double controlsH = 60;

  @override
  Widget build(BuildContext context) {
    final out = c.output;
    final state = _stateOf(c);
    final target = exercise.dosage.type == DosageType.reps ? exercise.dosage.amount : null;
    // Tutuşlu harekette sayaç tekrar değil, tutulan saniyeyi gösterir.
    final holdSpec = c.spec.pattern is HoldPattern;
    final counter = holdSpec ? (out?.heldMs ?? 0) ~/ 1000 : (out?.reps ?? 0);
    final targetSec = holdSpec && exercise.dosage.type == DosageType.time ? exercise.dosage.amount : null;
    final guide = state == CoachState.active ? c.guide : null;
    final show = out?.show;
    final lowConfidence = state == CoachState.active && c.framesReceived > 30 && c.framesWithPose / c.framesReceived < 0.6;
    final message = c.stalled
        ? 'ev.live.cameraError'.tr()
        : guide == null
            ? (show != null ? cueText(show) : (lowConfidence ? 'ev.live.lowConfidence'.tr() : null))
            : null;
    // Büyük yazı ayarında da panel taşmasın: ölçek sınırlanır, yükseklikler ölçekle büyür.
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.25);
    final k = scaler.scale(1);

    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: scaler),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 8),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SizedBox(
            height: guideH * k,
            child: guide != null
                ? CoachGuidePanel(step: guide, hint: c.spec.hintKey != null ? 'ev.cue.${c.spec.hintKey}'.tr() : exercise.cue.of(evLang(context)))
                : Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    if (message != null)
                      Text(message, style: EvenlyText.subheading, textAlign: TextAlign.center, maxLines: 3, overflow: TextOverflow.ellipsis),
                    if (state == CoachState.calibrating) ...[
                      const SizedBox(height: 12),
                      EvProgressBar(out?.calibrationProgress ?? 0, color: EvenlyColors.coach),
                    ],
                  ]),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: controlsH * k,
            child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
              // tekrar sayılınca sayı büyüyüp yerine oturur
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 350),
                layoutBuilder: (current, _) => current ?? const SizedBox.shrink(), // eski sayı üstte kalmasın
                transitionBuilder: (child, a) => ScaleTransition(scale: Tween(begin: 1.6, end: 1.0).animate(CurvedAnimation(parent: a, curve: Curves.easeOutBack)), child: child),
                child: Text('$counter', key: ValueKey(counter), style: EvenlyText.counter.copyWith(fontSize: 44, height: 1)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text((holdSpec ? 'ev.live.held' : 'ev.live.reps').tr(), style: EvenlyText.overline.copyWith(color: EvenlyColors.text), maxLines: 1),
                  if (target != null && !holdSpec) Text('ev.live.target'.tr(args: ['$target']), style: EvenlyText.caption.copyWith(color: EvenlyColors.text), maxLines: 1),
                  if (targetSec != null) Text('ev.live.targetSec'.tr(args: ['$targetSec']), style: EvenlyText.caption.copyWith(color: EvenlyColors.text), maxLines: 1),
                ]),
              ),
              CoachRound(icon: c.paused ? Icons.play_arrow_rounded : Icons.pause_rounded, onTap: c.togglePause, label: (c.paused ? 'ev.live.resume' : 'ev.live.pause').tr()),
              const SizedBox(width: 10),
              SizedBox(width: 112, child: EvButton('ev.live.finish'.tr(), kind: EvButtonKind.coach, onPressed: onFinish)),
            ]),
          ),
        ]),
      ),
    );
  }
}

/// "Şimdi ne yapmalıyım?" paneli: yönerge + oyunlaştırılmış hedef göstergesi
/// + form notu. Gösterge hedefe yaklaşmayı gösterir; doğruluk puanı DEĞİLDİR.
class CoachGuidePanel extends StatelessWidget {
  final GuideStep step;
  final String hint;
  const CoachGuidePanel({super.key, required this.step, required this.hint});

  @override
  Widget build(BuildContext context) {
    final holding = step.countdown != null;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
      decoration: BoxDecoration(
        color: EvenlyColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: (holding ? EvenlyColors.move : EvenlyColors.coach).withValues(alpha: 0.45)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Expanded(
          child: Row(children: [
            SizedBox(
              width: 34,
              child: step.arrow == -1 ? const Icon(Icons.arrow_back_rounded, color: EvenlyColors.coach, size: 30) : null,
            ),
            Expanded(
              child: Center(
                child: Text('ev.cue.${step.key}'.tr(),
                    style: EvenlyText.subheading, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis),
              ),
            ),
            SizedBox(
              width: 34,
              child: step.arrow == 1 ? const Icon(Icons.arrow_forward_rounded, color: EvenlyColors.coach, size: 30) : null,
            ),
          ]),
        ),
        _TargetMeter(step: step),
        const SizedBox(height: 6),
        Text(hint, style: EvenlyText.small.copyWith(color: EvenlyColors.textBody), textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
      ]),
    );
  }
}

/// Oyun gibi hedef göstergesi:
///  - hedefe doğru: çubuk dolar, renk mavi → amber → yeşil, sağ uçta hedef bayrağı;
///  - hedefte tutarken: yeşil parlar, tutma zamanlayıcısı dolar, kalan saniye büyük;
///  - sağ/sol taraf işaretleri bu tekrarda tamamlananları gösterir.
class _TargetMeter extends StatelessWidget {
  final GuideStep step;
  const _TargetMeter({required this.step});

  static Color _colorFor(double p, bool holding) {
    if (holding || p >= 1) return EvenlyColors.move;
    if (p >= 0.7) return EvenlyColors.breath;
    return EvenlyColors.coach;
  }

  @override
  Widget build(BuildContext context) {
    final holding = step.countdown != null;
    final p = (step.progress ?? 0).clamp(0.0, 1.0);
    final color = _colorFor(p, holding);
    return SizedBox(
      height: 30,
      child: Row(children: [
        if (step.sides != null) ...[
          _SideDot(label: 'ev.live.sideR'.tr(), done: step.sides!.contains('right')),
          const SizedBox(width: 4),
          _SideDot(label: 'ev.live.sideL'.tr(), done: step.sides!.contains('left')),
          const SizedBox(width: 10),
        ],
        Expanded(
          child: LayoutBuilder(builder: (context, box) {
            return Stack(alignment: Alignment.centerLeft, clipBehavior: Clip.none, children: [
              Container(
                height: 14,
                decoration: BoxDecoration(color: EvenlyColors.surfaceHigh, borderRadius: BorderRadius.circular(7)),
              ),
              TweenAnimationBuilder<double>(
                tween: Tween(end: p),
                duration: const Duration(milliseconds: 140),
                builder: (context, v, _) => Container(
                  width: box.maxWidth * v,
                  height: 14,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(7),
                    gradient: LinearGradient(colors: [EvenlyColors.coach, color]),
                    boxShadow: holding || p >= 1 ? [BoxShadow(color: color.withValues(alpha: 0.7), blurRadius: 14, spreadRadius: 1)] : null,
                  ),
                ),
              ),
              // hedef bayrağı
              Positioned(
                right: -2,
                child: Icon(holding ? Icons.check_circle_rounded : Icons.flag_rounded, size: 22, color: p >= 1 || holding ? EvenlyColors.move : EvenlyColors.textMuted),
              ),
            ]);
          }),
        ),
        if (holding) ...[
          const SizedBox(width: 10),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            layoutBuilder: (current, _) => current ?? const SizedBox.shrink(), // eski sayı üstte kalmasın
            transitionBuilder: (child, a) => ScaleTransition(scale: a, child: child),
            child: Text('${step.countdown}', key: ValueKey(step.countdown), style: EvenlyText.counter.copyWith(color: EvenlyColors.move, fontSize: 30, height: 1)),
          ),
        ],
      ]),
    );
  }
}

class _SideDot extends StatelessWidget {
  final String label;
  final bool done;
  const _SideDot({required this.label, required this.done});

  @override
  Widget build(BuildContext context) => AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        height: 26,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(13),
          color: done ? EvenlyColors.move : Colors.transparent,
          border: Border.all(color: done ? EvenlyColors.move : EvenlyColors.textMuted, width: 1.5),
        ),
        child: Text(label, style: EvenlyText.small.copyWith(color: done ? EvenlyColors.onMove : EvenlyColors.textMuted, fontWeight: FontWeight.w800)),
      );
}

class CoachPill extends StatelessWidget {
  final String text;
  final Color color;
  const CoachPill({super.key, required this.text, required this.color});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.55), borderRadius: BorderRadius.circular(20), border: Border.all(color: color.withValues(alpha: 0.7))),
        child: Text(text, style: EvenlyText.small.copyWith(color: color)),
      );
}

class CoachRound extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String label;
  const CoachRound({super.key, required this.icon, required this.onTap, required this.label});
  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        child: Material(
          color: Colors.black.withValues(alpha: 0.55),
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(width: 52, height: 52, child: Icon(icon, color: EvenlyColors.text)),
          ),
        ),
      );
}

/// Ölçek yardımcıları (test ve önizleme için dışa açık).
double uprightAspect(int w, int h, int rotation) => ((rotation ~/ 90) % 2 == 1) ? h / w : w / h;
double clamp01(double v) => math.min(1, math.max(0, v));

class _InterruptedNote extends StatelessWidget {
  const _InterruptedNote();
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.all(24),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.75), borderRadius: BorderRadius.circular(18)),
        child: Text('ev.live.cameraInterrupted'.tr(), style: EvenlyText.subheading, textAlign: TextAlign.center),
      );
}

/// Algılama uzun süre yetersiz kalınca gösterilen seçenekler.
class CoachHelpCard extends StatelessWidget {
  final VoidCallback onReposition;
  final VoidCallback onRecalibrate;
  final VoidCallback onNoCamera;
  const CoachHelpCard({super.key, required this.onReposition, required this.onRecalibrate, required this.onNoCamera});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
        decoration: BoxDecoration(color: EvenlyColors.surface.withValues(alpha: 0.95), borderRadius: BorderRadius.circular(22)),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('ev.live.helpTitle'.tr(), style: EvenlyText.heading, textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text('ev.live.helpBody'.tr(), style: EvenlyText.body, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          EvButton('ev.live.helpReposition'.tr(), kind: EvButtonKind.coach, onPressed: onReposition),
          const SizedBox(height: 6),
          EvButton('ev.live.helpRecalibrate'.tr(), kind: EvButtonKind.ghost, onPressed: onRecalibrate),
          EvButton('ev.live.helpNoCamera'.tr(), kind: EvButtonKind.ghost, onPressed: onNoCamera),
        ]),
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
