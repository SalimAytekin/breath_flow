import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../../body/application/evenly_voice.dart';
import '../../body/domain/body_models.dart';
import '../application/coach_guide.dart';
import '../application/coach_history.dart';
import '../application/live_coach_controller.dart';
import '../engine/cue_manager.dart';
import '../engine/movement_analyzer.dart';
import '../engine/movement_spec.dart';
import '../platform/pose_stream.dart';
import 'coach_result_screen.dart';

/// Motor ipucu anahtarını ekrandaki/sesli metne çevirir.
String cueText(Cue c) => c.kind == CueKind.rep ? c.args.join() : 'ev.cue.${c.key}'.tr(args: c.args.isEmpty ? null : c.args);

// ─────────────────────────── kurulum ───────────────────────────

/// Kamera açılmadan önce: telefon yerleşimi, açı ve izin.
class CoachSetupScreen extends StatelessWidget {
  final Exercise exercise;
  final MovementSpec spec;
  final bool beta;
  const CoachSetupScreen({super.key, required this.exercise, required this.spec, this.beta = true});

  Future<void> _open(BuildContext context) async {
    var status = await Permission.camera.status;
    if (!status.isGranted) status = await Permission.camera.request();
    if (!context.mounted) return;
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
      return;
    }
    await Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => LiveCoachScreen(exercise: exercise, spec: spec, beta: beta)));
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
          if (beta) Align(alignment: Alignment.centerLeft, child: EvTag('ev.live.betaBadge'.tr(), color: EvenlyColors.coach)),
          const SizedBox(height: 10),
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
  const LiveCoachScreen({super.key, required this.exercise, required this.spec, this.beta = true, this.source});

  @override
  State<LiveCoachScreen> createState() => _LiveCoachScreenState();
}

class _LiveCoachScreenState extends State<LiveCoachScreen> with WidgetsBindingObserver {
  late final LiveCoachController c;
  final voice = EvenlyVoice();
  bool _front = true;

  /// Gerçek cihazda native önizleme; testlerde enjekte edilen sahte kaynak.
  bool get _native => widget.source == null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    c = LiveCoachController(spec: widget.spec, source: widget.source ?? MethodChannelPoseSource(), onSpeak: (cue) => voice.say(cueText(cue)));
    WakelockPlus.enable().catchError((_) {});
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      voice.init(evLang(context));
      // Native önizlemede kamera, görünüm oluşturulunca başlatılır (_CameraLayer.onCreated).
      if (!_native) c.start(front: _front);
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    // Arka plana geçince kamera serbest bırakılır, dönünce yeniden açılır.
    if (s == AppLifecycleState.paused && c.running) {
      c.source.stop();
    } else if (s == AppLifecycleState.resumed && c.phase == LiveCoachPhase.running) {
      c.phase = LiveCoachPhase.idle;
      c.start(front: _front);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    WakelockPlus.disable().catchError((_) {});
    voice.stop();
    c.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    final s = await c.finish();
    await voice.stop();
    if (!mounted) return;
    if (s.activeMs > 0) {
      context.read<CoachHistory>().add(CoachSessionRecord.fromSummary(widget.exercise.id, s, beta: widget.beta));
    }
    await Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => CoachResultScreen(exercise: widget.exercise, spec: widget.spec, summary: s, beta: widget.beta)));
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
                  ClipRect(child: _CameraLayer(c: c, native: _native, onCreated: () => c.start(front: _front))),
                  Align(
                    alignment: Alignment.topCenter,
                    child: _TopBar(c: c, beta: widget.beta, onClose: () => Navigator.maybePop(context), onSwitch: _switchCamera),
                  ),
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

class _CameraLayer extends StatelessWidget {
  final LiveCoachController c;
  final bool native;
  final VoidCallback onCreated;
  const _CameraLayer({required this.c, required this.native, required this.onCreated});

  static const viewType = 'com.breathflow.app/evenly_pose_preview';

  @override
  Widget build(BuildContext context) {
    // Önizleme ve iskelet native görünümde çizilir (CameraX PreviewView + ML Kit
    // örneğinin GraphicOverlay'i): yön, ön kamera aynası ve kırpma orada çözülür.
    return Stack(fit: StackFit.expand, children: [
      if (native)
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

CoachState _stateOf(LiveCoachController c) => c.paused ? CoachState.paused : (c.output?.state ?? CoachState.searching);

class _TopBar extends StatelessWidget {
  final LiveCoachController c;
  final bool beta;
  final VoidCallback onClose;
  final VoidCallback onSwitch;
  const _TopBar({required this.c, required this.beta, required this.onClose, required this.onSwitch});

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
        _Round(icon: Icons.close_rounded, onTap: onClose, label: 'ev.common.close'.tr()),
        const SizedBox(width: 8),
        Expanded(
          child: Wrap(spacing: 6, runSpacing: 6, children: [
            _Pill(text: 'ev.live.${state.name}'.tr(), color: stateColor),
            if (beta) _Pill(text: 'ev.live.betaShort'.tr(), color: EvenlyColors.coach),
          ]),
        ),
        _Round(icon: Icons.cameraswitch_rounded, onTap: onSwitch, label: 'ev.live.switchCamera'.tr()),
      ]),
    );
  }
}

/// Kameranın altındaki alan: o an ne yapılacağı (yönerge ya da konum mesajı),
/// form uyarısı, tekrar sayacı ve kontroller.
class _BottomPanel extends StatelessWidget {
  final LiveCoachController c;
  final Exercise exercise;
  final VoidCallback onFinish;
  const _BottomPanel({required this.c, required this.exercise, required this.onFinish});

  @override
  Widget build(BuildContext context) {
    final out = c.output;
    final state = _stateOf(c);
    final target = exercise.dosage.type == DosageType.reps ? exercise.dosage.amount : null;
    final guide = state == CoachState.active ? c.guide : null;
    final show = out?.show;
    final warning = guide != null && show != null && (show.kind == CueKind.form || show.kind == CueKind.safety) ? show : null;
    final lowConfidence = state == CoachState.active && c.framesReceived > 30 && c.framesWithPose / c.framesReceived < 0.6;
    final message = c.stalled
        ? 'ev.live.cameraError'.tr()
        : guide == null
            ? (show != null ? cueText(show) : (lowConfidence ? 'ev.live.lowConfidence'.tr() : null))
            : null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (warning != null) ...[
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.error_outline_rounded, color: EvenlyColors.breath, size: 20),
            const SizedBox(width: 6),
            Flexible(child: Text(cueText(warning), style: EvenlyText.bodyStrong.copyWith(color: EvenlyColors.breath), textAlign: TextAlign.center)),
          ]),
          const SizedBox(height: 8),
        ],
        if (guide != null)
          _GuidePanel(step: guide, hintKey: 'ev.cue.guide.hint.${c.spec.id}')
        else if (message != null)
          Text(message, style: EvenlyText.subheading, textAlign: TextAlign.center),
        if (state == CoachState.calibrating) ...[
          const SizedBox(height: 10),
          EvProgressBar(out?.calibrationProgress ?? 0, color: EvenlyColors.coach),
        ],
        const SizedBox(height: 8),
        Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          Text('${out?.reps ?? 0}', style: EvenlyText.counter.copyWith(fontSize: 44, height: 1)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Text('ev.live.reps'.tr(), style: EvenlyText.overline.copyWith(color: EvenlyColors.text)),
              if (target != null) Text('ev.live.target'.tr(args: ['$target']), style: EvenlyText.caption.copyWith(color: EvenlyColors.text)),
            ]),
          ),
          _Round(icon: c.paused ? Icons.play_arrow_rounded : Icons.pause_rounded, onTap: c.togglePause, label: (c.paused ? 'ev.live.resume' : 'ev.live.pause').tr()),
          const SizedBox(width: 10),
          SizedBox(width: 116, child: EvButton('ev.live.finish'.tr(), kind: EvButtonKind.coach, onPressed: onFinish)),
        ]),
      ]),
    );
  }
}

/// "Şimdi ne yapmalıyım?" paneli: büyük yönerge, yön oku, hedefe ilerleme
/// çubuğu, tutma geri sayımı ve hareketin kısa form notu.
class _GuidePanel extends StatelessWidget {
  final GuideStep step;
  final String hintKey;
  const _GuidePanel({required this.step, required this.hintKey});

  @override
  Widget build(BuildContext context) {
    final holding = step.countdown != null;
    final color = holding ? EvenlyColors.move : EvenlyColors.coach;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: EvenlyColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        Row(children: [
          if (step.arrow == -1) Icon(Icons.arrow_back_rounded, color: color, size: 32),
          Expanded(
            child: Text('ev.cue.${step.key}'.tr(), style: EvenlyText.subheading, textAlign: TextAlign.center),
          ),
          if (step.arrow == 1) Icon(Icons.arrow_forward_rounded, color: color, size: 32),
          if (holding)
            Padding(
              padding: const EdgeInsets.only(left: 10),
              child: Text('${step.countdown}', style: EvenlyText.counter.copyWith(color: color, fontSize: 44, height: 1)),
            ),
        ]),
        if (step.progress != null) ...[
          const SizedBox(height: 8),
          EvProgressBar(step.progress!, color: color),
        ],
        const SizedBox(height: 6),
        Text(hintKey.tr(), style: EvenlyText.small.copyWith(color: EvenlyColors.textBody), textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis),
      ]),
    );
  }
}

class _Pill extends StatelessWidget {
  final String text;
  final Color color;
  const _Pill({required this.text, required this.color});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.55), borderRadius: BorderRadius.circular(20), border: Border.all(color: color.withValues(alpha: 0.7))),
        child: Text(text, style: EvenlyText.small.copyWith(color: color)),
      );
}

class _Round extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String label;
  const _Round({required this.icon, required this.onTap, required this.label});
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
