import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/evenly_theme.dart';

/// Basit çizgi grafiği (ek paket yok): zaman içindeki ölçümler. Çizgi soldan
/// sağa çizilerek gelir; "animasyonları azalt" açıksa doğrudan çizilir.
class EvTrendChart extends StatelessWidget {
  /// Eskiden yeniye (zaman, değer).
  final List<(DateTime, double)> points;
  final Color color;
  final String Function(double v) format;
  final double height;
  final String? semanticsLabel;
  const EvTrendChart({
    super.key,
    required this.points,
    required this.format,
    this.color = EvenlyColors.move,
    this.height = 150,
    this.semanticsLabel,
  });

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final label = semanticsLabel ?? points.map((p) => format(p.$2)).join(', ');
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: TweenAnimationBuilder<double>(
          // Veri değişince yeniden çizilsin diye anahtar.
          key: ValueKey(points.length),
          tween: Tween(begin: still ? 1 : 0, end: 1),
          duration: still ? Duration.zero : const Duration(milliseconds: 1100),
          curve: Curves.easeOutCubic,
          builder: (_, t, __) => CustomPaint(
            painter: TrendPainter(
              points: points,
              color: color,
              progress: t,
              format: format,
              labelStyle: EvenlyText.small.copyWith(color: EvenlyColors.textMuted),
              valueStyle: EvenlyText.small.copyWith(color: EvenlyColors.text, fontWeight: FontWeight.w800),
            ),
          ),
        ),
      ),
    );
  }
}

class TrendPainter extends CustomPainter {
  final List<(DateTime, double)> points;
  final Color color;
  final double progress;
  final String Function(double v) format;
  final TextStyle labelStyle;
  final TextStyle valueStyle;
  TrendPainter({
    required this.points,
    required this.color,
    required this.progress,
    required this.format,
    required this.labelStyle,
    required this.valueStyle,
  });

  /// Değer aralığı; tek değer ya da düz çizgide çizgi ortada durur.
  static (double, double) range(List<double> v) {
    var lo = v.reduce(math.min);
    var hi = v.reduce(math.max);
    if (hi - lo < 1e-9) {
      lo -= 1;
      hi += 1;
    }
    final pad = (hi - lo) * 0.15;
    return (lo - pad, hi + pad);
  }

  /// Noktaların çizim alanındaki konumları (x zamana göre).
  static List<Offset> layout(List<(DateTime, double)> pts, Rect area) {
    if (pts.isEmpty) return const [];
    final (lo, hi) = range([for (final p in pts) p.$2]);
    final t0 = pts.first.$1.millisecondsSinceEpoch.toDouble();
    final t1 = pts.last.$1.millisecondsSinceEpoch.toDouble();
    final span = t1 - t0;
    return [
      for (var i = 0; i < pts.length; i++)
        Offset(
          span <= 0 ? (pts.length == 1 ? area.center.dx : area.left + area.width * i / (pts.length - 1)) : area.left + area.width * (pts[i].$1.millisecondsSinceEpoch - t0) / span,
          area.bottom - area.height * (pts[i].$2 - lo) / (hi - lo),
        ),
    ];
  }

  /// Çizginin [from]–[to] aralığındaki en yüksek (ekranda en üst) noktası.
  static double topOver(List<Offset> line, double from, double to) {
    var top = double.infinity;
    for (var i = 0; i < line.length; i++) {
      final a = line[i];
      if (a.dx >= from && a.dx <= to) top = math.min(top, a.dy);
      if (i == 0) continue;
      final b = line[i - 1];
      for (final x in [from, to]) {
        if (a.dx - b.dx > 0 && x >= b.dx && x <= a.dx) top = math.min(top, b.dy + (a.dy - b.dy) * (x - b.dx) / (a.dx - b.dx));
      }
    }
    return top.isFinite ? top : line.last.dy;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;
    final area = Rect.fromLTRB(8, 22, size.width - 8, size.height - 8);
    final grid = Paint()
      ..color = EvenlyColors.line.withValues(alpha: 0.6)
      ..strokeWidth = 1;
    for (var i = 0; i <= 2; i++) {
      final y = area.top + area.height * i / 2;
      canvas.drawLine(Offset(area.left, y), Offset(area.right, y), grid);
    }
    final pos = layout(points, area);
    final path = Path()..moveTo(pos.first.dx, pos.first.dy);
    for (final p in pos.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    // Çizginin [progress] kadarı ve altındaki hafif dolgu
    final metrics = path.computeMetrics().toList();
    final total = metrics.fold<double>(0, (s, m) => s + m.length);
    var remaining = total * progress;
    final drawn = Path();
    for (final m in metrics) {
      final take = math.min(remaining, m.length);
      drawn.addPath(m.extractPath(0, take), Offset.zero);
      remaining -= take;
      if (remaining <= 0) break;
    }
    if (pos.length > 1) {
      final clipRight = area.left + area.width * progress + 8;
      canvas.save();
      canvas.clipRect(Rect.fromLTRB(0, 0, clipRight, size.height));
      final fill = Path.from(path)
        ..lineTo(pos.last.dx, area.bottom)
        ..lineTo(pos.first.dx, area.bottom)
        ..close();
      canvas.drawPath(
        fill,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [color.withValues(alpha: 0.28), color.withValues(alpha: 0)],
          ).createShader(area),
      );
      canvas.restore();
      canvas.drawPath(
        drawn,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
    final dot = Paint()..color = color;
    final hole = Paint()..color = EvenlyColors.surface;
    for (var i = 0; i < pos.length; i++) {
      final appear = pos.length == 1 ? progress : ((progress * (pos.length - 1)) - i + 1).clamp(0.0, 1.0);
      if (appear <= 0) continue;
      final last = i == pos.length - 1;
      canvas.drawCircle(pos[i], (last ? 6 : 4) * appear, dot);
      if (!last) canvas.drawCircle(pos[i], 1.8 * appear, hole);
    }
    if (progress >= 0.98) {
      // Son değer etiketi (ve ilk değer, iki noktadan fazlaysa)
      _label(canvas, size, pos.last, format(points.last.$2), valueStyle, pos);
      if (pos.length > 1) _label(canvas, size, pos.first, format(points.first.$2), labelStyle, pos);
    }
  }

  void _label(Canvas canvas, Size size, Offset at, String text, TextStyle style, List<Offset> line) {
    final tp = TextPainter(text: TextSpan(text: text, style: style), textDirection: TextDirection.ltr, maxLines: 1)..layout(maxWidth: size.width / 2);
    final dx = (at.dx - tp.width / 2).clamp(0.0, size.width - tp.width);
    // Etiket kendi genişliği boyunca çizginin en yüksek yerinin üstünde durur.
    final above = topOver(line, dx, dx + tp.width) - tp.height - 8;
    final dy = above < 0 ? at.dy + 8 : above;
    tp.paint(canvas, Offset(dx, dy));
  }

  @override
  bool shouldRepaint(TrendPainter old) => old.progress != progress || old.points != points || old.color != color;
}
