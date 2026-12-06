import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../../body/application/evenly_voice.dart';
import '../../body/domain/body_models.dart';
import '../application/coach_history.dart';
import '../application/live_coach_controller.dart';
import '../engine/cue_manager.dart';
import '../engine/movement_analyzer.dart';
import '../engine/movement_spec.dart';
import '../engine/pose_frame.dart';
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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    c = LiveCoachController(spec: widget.spec, source: widget.source ?? MethodChannelPoseSource(), onSpeak: (cue) => voice.say(cueText(cue)));
    WakelockPlus.enable().catchError((_) {});
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      voice.init(evLang(context));
      c.start(front: _front);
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
          builder: (context, _) => Stack(
            fit: StackFit.expand,
            children: [
              _CameraLayer(c: c),
              SafeArea(child: _Hud(c: c, exercise: widget.exercise, beta: widget.beta, onClose: () => Navigator.maybePop(context), onFinish: _finish, onSwitch: _switchCamera)),
            ],
          ),
        ),
      ),
    );
  }
}

class _CameraLayer extends StatelessWidget {
  final LiveCoachController c;
  const _CameraLayer({required this.c});

  @override
  Widget build(BuildContext context) {
    if (c.phase == LiveCoachPhase.error) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text('ev.live.cameraError'.tr(), style: EvenlyText.heading, textAlign: TextAlign.center),
        ),
      );
    }
    final id = c.textureId;
    if (id == null) {
      return Center(child: Text('ev.live.starting'.tr(), style: EvenlyText.body));
    }
    final quarter = (c.rotation ~/ 90) % 4;
    final upright = quarter.isOdd;
    final w = (upright ? c.previewHeight : c.previewWidth).toDouble();
    final h = (upright ? c.previewWidth : c.previewHeight).toDouble();
    // Ön kamerada kullanıcı kendini ayna gibi görür; landmark'lar aynalanmamış
    // görüntüdedir, bu yüzden çizim de aynı dönüşümle aynalanır.
    final mirror = c.frontCamera;
    return FittedBox(
      fit: BoxFit.cover,
      child: SizedBox(
        width: w,
        height: h,
        child: Transform(
          alignment: Alignment.center,
          transform: Matrix4.diagonal3Values(mirror ? -1 : 1, 1, 1),
          child: Stack(fit: StackFit.expand, children: [
            RotatedBox(quarterTurns: quarter, child: Texture(textureId: id)),
            CustomPaint(painter: SkeletonPainter(c.output?.frame, faults: c.output?.activeFaults ?? const [], tracking: c.output?.state == CoachState.active)),
          ]),
        ),
      ),
    );
  }
}

/// İskelet çizimi. Noktalar normalize (x: 0..aspect, y: 0..1) olduğu için
/// tuvalin yüksekliğiyle ölçeklenir.
class SkeletonPainter extends CustomPainter {
  final PoseFrame? frame;
  final List<String> faults;
  final bool tracking;
  SkeletonPainter(this.frame, {this.faults = const [], this.tracking = false});

  static const bones = [
    (Lm.leftShoulder, Lm.rightShoulder), (Lm.leftHip, Lm.rightHip),
    (Lm.leftShoulder, Lm.leftHip), (Lm.rightShoulder, Lm.rightHip),
    (Lm.leftShoulder, Lm.leftElbow), (Lm.leftElbow, Lm.leftWrist),
    (Lm.rightShoulder, Lm.rightElbow), (Lm.rightElbow, Lm.rightWrist),
    (Lm.leftHip, Lm.leftKnee), (Lm.leftKnee, Lm.leftAnkle), (Lm.leftAnkle, Lm.leftHeel), (Lm.leftHeel, Lm.leftFootIndex),
    (Lm.rightHip, Lm.rightKnee), (Lm.rightKnee, Lm.rightAnkle), (Lm.rightAnkle, Lm.rightHeel), (Lm.rightHeel, Lm.rightFootIndex),
    (Lm.leftEar, Lm.rightEar),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final f = frame;
    if (f == null) return;
    final s = size.height;
    final color = faults.isNotEmpty ? EvenlyColors.breath : (tracking ? EvenlyColors.move : EvenlyColors.coach);
    final line = Paint()
      ..color = color.withValues(alpha: 0.9)
      ..strokeWidth = s * 0.008
      ..strokeCap = StrokeCap.round;
    final dot = Paint()..color = Colors.white;
    Offset o(Lm l) => Offset(f.p(l).x * s, f.p(l).y * s);
    for (final (a, b) in bones) {
      if (f.vis(a) < 0.5 || f.vis(b) < 0.5) continue;
      canvas.drawLine(o(a), o(b), line);
    }
    for (final l in Lm.values) {
      if (l.index > 0 && l.index < 7) continue; // göz noktaları gürültülü; çizilmez
      if (f.vis(l) < 0.5) continue;
      canvas.drawCircle(o(l), s * 0.007, dot);
    }
  }

  @override
  bool shouldRepaint(SkeletonPainter old) => old.frame != frame || old.tracking != tracking || old.faults.length != faults.length;
}

class _Hud extends StatelessWidget {
  final LiveCoachController c;
  final Exercise exercise;
  final bool beta;
  final VoidCallback onClose;
  final VoidCallback onFinish;
  final VoidCallback onSwitch;
  const _Hud({required this.c, required this.exercise, required this.beta, required this.onClose, required this.onFinish, required this.onSwitch});

  @override
  Widget build(BuildContext context) {
    final out = c.output;
    final state = c.paused ? CoachState.paused : (out?.state ?? CoachState.searching);
    final target = exercise.dosage.type == DosageType.reps ? exercise.dosage.amount : null;
    final show = out?.show;
    final lowConfidence = state == CoachState.active && c.framesReceived > 30 && c.framesWithPose / c.framesReceived < 0.6;
    final stateColor = switch (state) {
      CoachState.active => EvenlyColors.move,
      CoachState.calibrating => EvenlyColors.coach,
      CoachState.lost || CoachState.searching => EvenlyColors.danger,
      _ => EvenlyColors.breath,
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            _Round(icon: Icons.close_rounded, onTap: onClose, label: 'ev.common.close'.tr()),
            const SizedBox(width: 10),
            Expanded(
              child: Wrap(spacing: 8, runSpacing: 6, children: [
                _Pill(text: 'ev.live.${state.name}'.tr(), color: stateColor),
                if (beta) _Pill(text: 'ev.live.betaBadge'.tr(), color: EvenlyColors.coach),
              ]),
            ),
            _Round(icon: Icons.cameraswitch_rounded, onTap: onSwitch, label: 'ev.live.switchCamera'.tr()),
          ]),
          if (state == CoachState.calibrating) ...[
            const SizedBox(height: 12),
            EvProgressBar(out?.calibrationProgress ?? 0, color: EvenlyColors.coach),
          ],
          const Spacer(),
          if (show != null || c.stalled || lowConfidence)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.62), borderRadius: BorderRadius.circular(18)),
              child: Text(
                c.stalled ? 'ev.live.cameraError'.tr() : (show != null ? cueText(show) : 'ev.live.lowConfidence'.tr()),
                style: EvenlyText.heading,
                textAlign: TextAlign.center,
              ),
            ),
          const SizedBox(height: 12),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                Text('ev.live.reps'.tr(), style: EvenlyText.overline.copyWith(color: EvenlyColors.text)),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text('${out?.reps ?? 0}', style: EvenlyText.counter.copyWith(shadows: const [Shadow(blurRadius: 12)])),
                ),
                if (target != null) Text('ev.live.target'.tr(args: ['$target']), style: EvenlyText.caption.copyWith(color: EvenlyColors.text)),
                if ((out?.holdProgress ?? 0) > 0) ...[
                  const SizedBox(height: 8),
                  SizedBox(width: 160, child: EvProgressBar(out!.holdProgress, color: EvenlyColors.move)),
                ],
              ]),
            ),
            Column(mainAxisSize: MainAxisSize.min, children: [
              _Round(icon: c.paused ? Icons.play_arrow_rounded : Icons.pause_rounded, onTap: c.togglePause, label: (c.paused ? 'ev.live.resume' : 'ev.live.pause').tr()),
              const SizedBox(height: 12),
              SizedBox(width: 120, child: EvButton('ev.live.finish'.tr(), kind: EvButtonKind.coach, onPressed: onFinish)),
            ]),
          ]),
        ],
      ),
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
