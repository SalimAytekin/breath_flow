import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../evenly/glass/evenly_glass.dart';
import '../../../evenly/widgets/evenly_widgets.dart' show evReduceMotion;
import '../../../models/breathing_exercise.dart';

/// Soldaki dikey ilerleme: aşağıdan yukarıya dolar. [segments] 1 ise kesintisiz.
class PlayerGauge extends StatelessWidget {
  /// 0–1.
  final double value;
  final int segments;

  /// Değere varış süresi (tekrarda kısa, sürede bir saniye: akıcı ilerler).
  final Duration duration;

  /// Geçen seferin yeri (0–1): amber çizgi. Geçilince parlar.
  final double? rival;
  const PlayerGauge({super.key, required this.value, this.segments = 1, this.duration = const Duration(milliseconds: 320), this.rival});

  static const width = 9.0;
  static const _minSegment = 7.0, _gap = 4.0;

  /// Hedef tekrara göre parça sayısı: sığdığı sürece her tekrar bir parça. Sığmazsa
  /// bir parça 2, 5, 10… tekrarı gösterir ve kendi içinde kademeli dolar.
  static int segmentsFor(int target, double height) {
    if (target <= 1) return 1;
    final fits = math.max(3, (height + _gap) ~/ (_minSegment + _gap));
    for (final k in const [1, 2, 5, 10, 20, 50, 100, 200]) {
      final n = (target / k).ceil();
      if (n <= math.min(fits, 24)) return n;
    }
    return 3;
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: TweenAnimationBuilder<double>(
      tween: Tween(end: value.clamp(0, 1)),
      duration: evReduceMotion(context) ? Duration.zero : duration,
      curve: duration.inMilliseconds >= 1000 ? Curves.linear : Curves.easeOutCubic,
      builder: (_, v, _) => CustomPaint(size: const Size(width, double.infinity), painter: _GaugePainter(v, segments, rival)),
    ),
  );
}

class _GaugePainter extends CustomPainter {
  final double value;
  final int segments;
  final double? rival;
  const _GaugePainter(this.value, this.segments, this.rival);

  @override
  void paint(Canvas canvas, Size size) {
    final track = Paint()..color = GlassColors.trackOff;
    final fill =
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [GlassColors.mintTop, GlassColors.mintBottom],
          ).createShader(Offset.zero & size);
    const r = Radius.circular(PlayerGauge.width / 2);
    final gap = segments > 1 ? PlayerGauge._gap : 0.0;
    final h = (size.height - gap * (segments - 1)) / segments;
    for (var i = 0; i < segments; i++) {
      final bottom = size.height - i * (h + gap);
      final rr = RRect.fromLTRBR(0, bottom - h, size.width, bottom, r);
      canvas.drawRRect(rr, track);
      final part = (value * segments - i).clamp(0.0, 1.0);
      if (part <= 0.001) continue;
      canvas.save();
      canvas.clipRRect(rr);
      canvas.drawRRect(RRect.fromLTRBR(0, bottom - h * part, size.width, bottom, r), fill);
      canvas.restore();
    }
    final at = rival;
    if (at == null) return;
    // Parçaların arasına denk gelir: geçen sefer burada bitmişti.
    final y = size.height + gap / 2 - at * (size.height + gap), passed = value > at + 0.001;
    canvas.drawRRect(
      RRect.fromLTRBR(-4, y - 2, size.width + 4, y + 2, const Radius.circular(2)),
      Paint()..color = passed ? GlassColors.amber : GlassColors.amber.withValues(alpha: 0.75),
    );
  }

  @override
  bool shouldRepaint(_GaugePainter old) => old.value != value || old.segments != segments || old.rival != rival;
}

/// Dinlenmenin amber halkası: kalan süre kadar dolu, saat yönünde boşalır.
class RestRing extends StatelessWidget {
  final double value;
  final double size;
  final Widget child;
  const RestRing({super.key, required this.value, required this.size, required this.child});

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: TweenAnimationBuilder<double>(
      tween: Tween(end: value.clamp(0, 1)),
      duration: evReduceMotion(context) ? Duration.zero : const Duration(seconds: 1),
      builder: (_, v, inner) => CustomPaint(painter: _RingPainter(v), child: inner),
      child: Center(child: child),
    ),
  );
}

class _RingPainter extends CustomPainter {
  final double value;
  const _RingPainter(this.value);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width * 0.026 + 1;
    final rect = (Offset.zero & size).deflate(w / 2 + 2);
    Paint stroke(Color c, double width) =>
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = width
          ..color = c;
    canvas.drawCircle(rect.center, rect.width / 2, stroke(const Color(0x57A9AD93), w));
    if (value <= 0.002) return;
    final sweep = value * 2 * math.pi;
    void arc(Paint p) => canvas.drawArc(rect, -math.pi / 2, sweep, false, p);
    arc(stroke(const Color(0x66E8953A), w * 3.4)..maskFilter = MaskFilter.blur(BlurStyle.normal, w * 2.6));
    arc(stroke(const Color(0xB3F0A03C), w * 1.5)..maskFilter = MaskFilter.blur(BlurStyle.normal, w * 0.7));
    arc(stroke(const Color(0xFFFCDB96), w));
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.value != value;
}

/// Antrenman içindeki nefes küresi: üst üste binen ışıklı ince camlar.
///
/// Boyu protokolün saniyesinden hesaplanır ([levelAt]); sayaç durunca küre de durur.
/// "Hareketi azalt" açıksa boyu sabittir, yalnız aşamaya göre parlaklığı değişir.
class WorkoutBreathOrb extends StatefulWidget {
  final double size;
  final List<BreathingStep> steps;

  /// Geçen saniye; null ise hazırlık (küre küçük ve sakin bekler).
  final int? elapsed;
  final bool running;
  const WorkoutBreathOrb({super.key, required this.size, required this.steps, required this.elapsed, required this.running});

  /// Nefesin doluluğu, 0 (boş) – 1 (dolu). Al'da büyür, tut'ta kalır, ver'de küçülür.
  static double levelAt(List<BreathingStep> steps, double t) {
    final cycle = steps.fold<int>(0, (s, x) => s + x.duration);
    if (cycle <= 0) return 0;
    var pos = t % cycle;
    for (final s in steps) {
      if (pos < s.duration) {
        final f = 0.5 - 0.5 * math.cos(pos / s.duration * math.pi);
        return switch (s.type) {
          BreathingStepType.inhale => f,
          BreathingStepType.hold => 1,
          BreathingStepType.exhale => 1 - f,
          BreathingStepType.holdAfterExhale => 0,
        };
      }
      pos -= s.duration;
    }
    return 0;
  }

  @override
  State<WorkoutBreathOrb> createState() => WorkoutBreathOrbState();
}

class WorkoutBreathOrbState extends State<WorkoutBreathOrb> with SingleTickerProviderStateMixin {
  late final _t = AnimationController.unbounded(vsync: this, value: (widget.elapsed ?? 0).toDouble());

  @visibleForTesting
  double get level => widget.elapsed == null ? 0 : WorkoutBreathOrb.levelAt(widget.steps, _t.value);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _follow();
  }

  @override
  void didUpdateWidget(WorkoutBreathOrb oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.elapsed != widget.elapsed || oldWidget.running != widget.running) _follow();
  }

  /// Her saniyede bir sonraki saniyeye doğru kesintisiz ilerler.
  void _follow() {
    final e = widget.elapsed;
    if (e == null || evReduceMotion(context)) {
      _t.value = (e ?? 0).toDouble();
      return;
    }
    if (!widget.running) return _t.stop();
    if (_t.value > e + 1.05 || _t.value < e - 1.05) _t.value = e.toDouble();
    _t.animateTo(e + 1.0, duration: const Duration(seconds: 1), curve: Curves.linear);
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(child: CustomPaint(size: Size.square(widget.size), painter: _OrbPainter(_t, () => level, evReduceMotion(context)))),
  );
}

class _OrbPainter extends CustomPainter {
  final Animation<double> t;
  final double Function() level;
  final bool still;
  _OrbPainter(this.t, this.level, this.still) : super(repaint: t);

  static const _light = Color(0xFFFFD586), _deep = Color(0xFFE79A34);

  @override
  void paint(Canvas canvas, Size size) {
    final l = level();
    final grow = still ? 0.7 : l;
    final c = size.center(Offset.zero);
    final full = size.shortestSide / 2;
    final r = full * (0.50 + 0.38 * grow);
    final time = still ? 0.0 : t.value;

    canvas.drawCircle(
      c,
      full,
      Paint()
        ..shader = RadialGradient(
          colors: [_deep.withValues(alpha: 0.12 + 0.05 * l), _deep.withValues(alpha: 0.17 + 0.13 * l), _deep.withValues(alpha: 0)],
          stops: const [0, 0.62, 1],
        ).createShader(Rect.fromCircle(center: c, radius: full)),
    );

    const n = 5;
    for (var i = 0; i < n; i++) {
      final a = i * 2 * math.pi / n + time * 0.11;
      final off = r * (0.13 + 0.03 * math.sin(time * 0.5 + i * 1.7));
      final rr = r * (0.88 + 0.06 * math.sin(i * 2.4));
      // Tam daire değil: hafifçe basık ve dönük, organik dursun.
      canvas.save();
      canvas.translate(c.dx + math.cos(a) * off, c.dy + math.sin(a) * off);
      canvas.rotate(a * 0.7);
      final box = Rect.fromCenter(center: Offset.zero, width: rr * 2, height: rr * 1.92);
      canvas.drawOval(
        box,
        Paint()
          ..shader = RadialGradient(
            colors: [_deep.withValues(alpha: 0.01), _deep.withValues(alpha: 0.04), _light.withValues(alpha: 0.24 + 0.08 * l)],
            stops: const [0, 0.68, 1],
          ).createShader(box),
      );
      // Işık çevrede dolaşır: bir yanda parlak, karşısında sönük.
      Shader rim(double k) => SweepGradient(
        colors: [
          for (final x in const [0.95, 0.42, 0.16, 0.42, 0.95]) _light.withValues(alpha: x * k),
        ],
      ).createShader(box);
      canvas.drawOval(
        box,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * 0.06
          ..shader = rim(0.8)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.04),
      );
      canvas.drawOval(
        box,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..shader = rim(1),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_OrbPainter old) => old.t != t || old.still != still;
}
