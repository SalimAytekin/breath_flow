import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';

import '../glass/evenly_glass.dart';
import '../theme/evenly_theme.dart';
import 'evenly_widgets.dart' show evReduceMotion;

/// Basit çizgi grafiği (ek paket yok): zaman içindeki ölçümler. Altta ölçüm
/// tarihleri, üstte seçili ölçümün tarihi ve değeri yazar; dokununca ya da parmak
/// sürüklenince en yakın ölçüm seçilir. Çizgi soldan sağa bir kez çizilir;
/// "hareketi azalt" açıksa doğrudan gelir.
class EvTrendChart extends StatefulWidget {
  /// Eskiden yeniye (zaman, değer).
  final List<(DateTime, double)> points;
  final Color color;
  final String Function(double v) format;

  /// Soldaki en düşük ve en yüksek değer. Sayı olmayan ölçeklerde null.
  final String Function(double v)? axis;
  final double height;

  /// Ekran okuyucuda grafiğin adı.
  final String? semanticsLabel;
  const EvTrendChart({
    super.key,
    required this.points,
    required this.format,
    this.axis,
    this.color = EvenlyColors.move,
    this.height = 150,
    this.semanticsLabel,
  });

  @override
  State<EvTrendChart> createState() => _EvTrendChartState();
}

class _EvTrendChartState extends State<EvTrendChart> {
  /// Seçili ölçüm; null ise son ölçüm.
  int? _picked;

  int get _last => widget.points.length - 1;
  int get _index => (_picked ?? _last).clamp(0, _last);

  @override
  void didUpdateWidget(EvTrendChart old) {
    super.didUpdateWidget(old);
    // Yeni kayıtta en yeni ölçüm gösterilir.
    if (old.points.length != widget.points.length) _picked = null;
  }

  void _pick(int i) {
    if (i == _index) return;
    GlassHaptics.selection();
    setState(() => _picked = i);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.points.isEmpty) return const SizedBox.shrink();
    final locale = context.locale.toString();
    final thisYear = DateTime.now().year;
    String date(DateTime d) => (d.year == thisYear ? DateFormat.MMMd(locale) : DateFormat.yMMMd(locale)).format(d);
    String say(int i) => '${date(widget.points[i].$1)}, ${widget.format(widget.points[i].$2)}';
    final i = _index;
    final scaler = MediaQuery.textScalerOf(context);
    return Semantics(
      container: true,
      label: widget.semanticsLabel,
      value: say(i),
      increasedValue: i < _last ? say(i + 1) : null,
      decreasedValue: i > 0 ? say(i - 1) : null,
      onIncrease: i < _last ? () => _pick(i + 1) : null,
      onDecrease: i > 0 ? () => _pick(i - 1) : null,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: '${date(widget.points[i].$1)}  ·  '),
                TextSpan(text: widget.format(widget.points[i].$2), style: GlassType.strong(15)),
              ],
            ),
            style: GlassType.soft,
          ),
          LayoutBuilder(
            builder: (context, c) {
              final label = GlassType.soft.copyWith(fontSize: 12);
              final axis = widget.axis;
              final (lo, hi) = TrendPainter.bounds([for (final p in widget.points) p.$2]);
              final gutter = axis == null ? 0.0 : [axis(lo), axis(hi)].map((s) => _width(s, label, scaler)).reduce(math.max) + 8;
              final dateH = scaler.scale(12) * 1.4;
              final size = Size(c.maxWidth, widget.height + dateH);
              final area = Rect.fromLTRB(gutter + 8, 14, size.width - 8, size.height - dateH - 10 - _foot);
              final at = TrendPainter.layout(widget.points, area);
              void near(Offset p) {
                var best = 0;
                for (var k = 1; k < at.length; k++) {
                  if ((at[k].dx - p.dx).abs() < (at[best].dx - p.dx).abs()) best = k;
                }
                _pick(best);
              }

              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (d) => near(d.localPosition),
                onHorizontalDragStart: (d) => near(d.localPosition),
                onHorizontalDragUpdate: (d) => near(d.localPosition),
                child: SizedBox.fromSize(
                  size: size,
                  child: TweenAnimationBuilder<double>(
                    // Veri değişince yeniden çizilsin diye anahtar.
                    key: ValueKey(widget.points.length),
                    tween: Tween(begin: evReduceMotion(context) ? 1 : 0, end: 1),
                    duration: evReduceMotion(context) ? Duration.zero : const Duration(milliseconds: 1100),
                    curve: Curves.easeOutCubic,
                    builder:
                        (_, t, __) => CustomPaint(
                          painter: TrendPainter(
                            at: at,
                            area: area,
                            color: widget.color,
                            progress: t,
                            selected: i,
                            dates: [for (final p in widget.points) DateFormat.MMMd(locale).format(p.$1)],
                            low: axis?.call(lo),
                            high: hi == lo ? null : axis?.call(hi),
                            label: label,
                            scaler: scaler,
                          ),
                        ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  static double _width(String s, TextStyle style, TextScaler scaler) {
    final p = TextPainter(text: TextSpan(text: s, style: style), textDirection: TextDirection.ltr, textScaler: scaler, maxLines: 1)..layout();
    final w = p.width;
    p.dispose();
    return w;
  }
}

/// En düşük noktanın altında dolguya kalan pay.
const _foot = 12.0;

class TrendPainter extends CustomPainter {
  /// Ölçümlerin çizim alanındaki yerleri.
  final List<Offset> at;
  final Rect area;
  final Color color;
  final double progress;
  final int selected;
  final List<String> dates;
  final String? low;
  final String? high;
  final TextStyle label;
  final TextScaler scaler;
  const TrendPainter({
    required this.at,
    required this.area,
    required this.color,
    required this.progress,
    required this.selected,
    required this.dates,
    required this.label,
    required this.scaler,
    this.low,
    this.high,
  });

  static (double, double) bounds(List<double> v) => (v.reduce(math.min), v.reduce(math.max));

  /// Noktaların yeri: x zamana, y değere göre. En yüksek değer üst çizgide, en
  /// düşük değer alt çizgide; hepsi aynıysa çizgi ortada durur.
  static List<Offset> layout(List<(DateTime, double)> pts, Rect area) {
    if (pts.isEmpty) return const [];
    final (lo, hi) = bounds([for (final p in pts) p.$2]);
    final t0 = pts.first.$1.millisecondsSinceEpoch.toDouble();
    final span = pts.last.$1.millisecondsSinceEpoch - t0;
    return [
      for (var i = 0; i < pts.length; i++)
        Offset(
          pts.length == 1
              ? area.center.dx
              : area.left + area.width * (span <= 0 ? i / (pts.length - 1) : (pts[i].$1.millisecondsSinceEpoch - t0) / span),
          hi - lo < 1e-9 ? area.center.dy : area.bottom - area.height * (pts[i].$2 - lo) / (hi - lo),
        ),
    ];
  }

  /// Hangi tarihler yazılır: önce seçili, sonra ilk ve son, sonra sığan aralar.
  static Set<int> shownDates(List<double> left, List<double> width, int selected, {double gap = 10}) {
    final n = left.length, out = <int>{};
    for (final i in [selected, 0, n - 1, for (var k = 1; k < n - 1; k++) k]) {
      if (out.contains(i)) continue;
      if (out.every((o) => left[i] >= left[o] + width[o] + gap || left[i] + width[i] + gap <= left[o])) out.add(i);
    }
    return out;
  }

  TextPainter _text(String s, TextStyle style) =>
      TextPainter(text: TextSpan(text: s, style: style), textDirection: TextDirection.ltr, textScaler: scaler, maxLines: 1)..layout();

  @override
  void paint(Canvas canvas, Size size) {
    if (at.isEmpty) return;
    final grid =
        Paint()
          ..color = const Color(0x2EEDF7F0)
          ..strokeWidth = 1;
    final ys = at.map((p) => p.dy);
    for (final (y, text) in [(ys.reduce(math.min), high), (ys.reduce(math.max), low)]) {
      canvas.drawLine(Offset(area.left - 4, y), Offset(area.right, y), grid);
      if (text == null) continue;
      final p = _text(text, label);
      p.paint(canvas, Offset(0, y - p.height / 2));
      p.dispose();
    }

    // Seçili ölçümden tarihine inen ince çizgi.
    final s = at[selected];
    canvas.drawLine(
      s,
      Offset(s.dx, area.bottom + _foot + 6),
      Paint()
        ..color = color.withValues(alpha: 0.55 * progress)
        ..strokeWidth = 1.4,
    );

    if (at.length > 1) {
      final path = Path()..moveTo(at.first.dx, at.first.dy);
      for (final p in at.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      final fill =
          Path.from(path)
            ..lineTo(at.last.dx, area.bottom + _foot)
            ..lineTo(at.first.dx, area.bottom + _foot)
            ..close();
      canvas.save();
      canvas.clipRect(Rect.fromLTRB(0, 0, area.left + (area.width + 8) * progress, size.height));
      canvas.drawPath(
        fill,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [color.withValues(alpha: 0.26), color.withValues(alpha: 0)],
          ).createShader(area),
      );
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.6
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
      canvas.restore();
    }
    for (final (i, p) in at.indexed) {
      final k = at.length == 1 ? progress : ((progress * (at.length - 1)) - i + 1).clamp(0.0, 1.0);
      if (k <= 0) continue;
      if (i == selected) {
        final halo = Rect.fromCircle(center: p, radius: 14);
        canvas.drawCircle(
          p,
          14,
          Paint()..shader = RadialGradient(colors: [color.withValues(alpha: 0.6 * k), color.withValues(alpha: 0)]).createShader(halo),
        );
        canvas.drawCircle(p, 6 * k, Paint()..color = Color.lerp(color, Colors.white, 0.6)!);
      } else {
        canvas.drawCircle(p, 4 * k, Paint()..color = color);
        canvas.drawCircle(p, 1.8 * k, Paint()..color = const Color(0xFF1C2A22));
      }
    }

    final texts = [for (final (i, d) in dates.indexed) _text(d, i == selected ? GlassType.strong(12) : label)];
    final left = [for (final (i, p) in texts.indexed) (at[i].dx - p.width / 2).clamp(0.0, math.max(0.0, size.width - p.width)).toDouble()];
    for (final i in shownDates(left, [for (final p in texts) p.width], selected)) {
      texts[i].paint(canvas, Offset(left[i], size.height - texts[i].height));
    }
    for (final p in texts) {
      p.dispose();
    }
  }

  @override
  bool shouldRepaint(TrendPainter old) =>
      old.progress != progress || old.selected != selected || old.color != color || old.area != area || old.scaler != scaler || !_same(old.at, at);

  static bool _same(List<Offset> a, List<Offset> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
