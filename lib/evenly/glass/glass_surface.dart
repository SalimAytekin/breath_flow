import 'package:flutter/material.dart';

import '../widgets/evenly_widgets.dart' show EvPressable, evReduceMotion;
import 'glass_motion.dart';
import 'glass_quality.dart';
import 'glass_tokens.dart';

/// Koyu yeşil, atmosferik zemin. Durağan degradeler: görsel dosyası, bulanıklık
/// ve animasyon yok; bir kez çizilir, kaydırmada yeniden boyanmaz.
class GlassAtmosphere extends StatelessWidget {
  final Widget child;
  const GlassAtmosphere({super.key, required this.child});

  @override
  Widget build(BuildContext context) =>
      Stack(fit: StackFit.expand, children: [const RepaintBoundary(child: CustomPaint(painter: _AtmospherePainter(), isComplex: true)), child]);
}

class _AtmospherePainter extends CustomPainter {
  const _AtmospherePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final r = Offset.zero & size;
    canvas.drawRect(
      r,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0, 0.4, 1],
          colors: [GlassColors.baseTop, GlassColors.baseMid, GlassColors.baseBottom],
        ).createShader(r),
    );
    void glow(double x, double y, double radius, double alpha, [Color c = GlassColors.glow]) {
      final o = Offset(size.width * x, size.height * y);
      final box = Rect.fromCircle(center: o, radius: size.width * radius);
      canvas.drawRect(
        r,
        Paint()
          ..shader = RadialGradient(
            colors: [c.withValues(alpha: alpha), c.withValues(alpha: alpha * 0.45), c.withValues(alpha: 0)],
            stops: const [0, 0.45, 1],
          ).createShader(box),
      );
    }

    glow(0.02, 0.01, 0.85, GlassColors.glowPeak);
    glow(0.75, 0.0, 0.6, 0.18);
    glow(-0.05, 0.42, 0.7, 0.30);
    glow(1.05, 0.72, 0.75, 0.20);
    glow(0.1, 0.98, 0.7, 0.26);
    glow(1.0, 0.36, 0.6, 0.35, const Color(0xFF0C1712));
  }

  @override
  bool shouldRepaint(_AtmospherePainter old) => false;
}

enum GlassTone { clear, mint, amber, dark }

/// Temel cam yüzey.
///
/// Arkasını bulanıklaştırmaz: zemin zaten yumuşak bir degrade olduğu için
/// bulanıklık aynı pikselleri üretir, yalnız maliyet ekler. Cam duygusu yarı
/// saydam dolgu, ışığı yukarıdan alan ince kenar ve dışa düşen gölgeyle gelir.
/// Altından içerik GEÇEN tek yüzey yüzen menüdür; gerçek blur yalnız oradadır.
class GlassPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final BorderRadius? borderRadius;
  final double radius;
  final GlassTone tone;
  final bool shadow;
  final VoidCallback? onTap;
  const GlassPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(GlassSpace.inset),
    this.radius = GlassSpace.radiusCard,
    this.borderRadius,
    this.tone = GlassTone.clear,
    this.shadow = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final br = borderRadius ?? BorderRadius.circular(radius);
    final surface = GlassQualityBuilder(
      builder:
          (context, q) => CustomPaint(
            painter: GlassPainter(radius: br, tone: tone, quality: q, shadow: shadow),
            child: GlassTouch(borderRadius: br, onTap: onTap, child: Padding(padding: padding, child: child)),
          ),
    );
    return onTap == null ? surface : EvPressable(scale: 0.98, child: surface);
  }
}

class GlassPainter extends CustomPainter {
  final BorderRadius radius;
  final GlassTone tone;
  final GlassQuality quality;
  final bool shadow;

  /// Altında zaten dolgu (ör. bulanık arka plan) varsa yalnız ton ve kenar.
  final double fill;
  const GlassPainter({required this.radius, this.tone = GlassTone.clear, required this.quality, this.shadow = true, this.fill = 1});

  static (Color, Color) fillOf(GlassTone t) => switch (t) {
    GlassTone.clear => (const Color(0x1FE6F5EA), const Color(0x0DDDEFE2)),
    GlassTone.mint => (const Color(0x3A6FAF88), const Color(0x2B4F8F69)),
    GlassTone.amber => (const Color(0x38E0A868), const Color(0x1AC98F50)),
    GlassTone.dark => (const Color(0xB31B1D19), const Color(0xCC161915)),
  };

  static Color solidOf(GlassTone t) => switch (t) {
    GlassTone.clear => GlassColors.solid,
    GlassTone.mint => const Color(0xFF2C4C3A),
    GlassTone.amber => const Color(0xFF3A3225),
    GlassTone.dark => const Color(0xFF191C18),
  };

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rr = radius.toRRect(rect);
    if (shadow && quality == GlassQuality.full) {
      // Yalnız dışa: yarı saydam yüzeyin içinden gölge görünmesin.
      canvas.save();
      canvas.clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(rect.inflate(40))
          ..addRRect(rr),
      );
      canvas.drawRRect(
        rr.shift(const Offset(0, 6)),
        Paint()
          ..color = const Color(0x42050B08)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
      );
      canvas.restore();
    }
    if (quality == GlassQuality.solid) {
      canvas.drawRRect(rr, Paint()..color = solidOf(tone));
    } else {
      final (a, b) = fillOf(tone);
      canvas.drawRRect(
        rr,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [a.withValues(alpha: a.a * fill), b.withValues(alpha: b.a * fill)],
          ).createShader(rect),
      );
    }
    paintEdge(canvas, rr, rect, amber: tone == GlassTone.amber, strong: quality == GlassQuality.solid);
  }

  /// Işığı sol üstten alan ince kenar; sağ altta zayıf bir karşılık.
  static void paintEdge(Canvas canvas, RRect rr, Rect rect, {bool amber = false, bool strong = false}) {
    final c = amber ? GlassColors.amberTop : const Color(0xFFE9F7EE);
    canvas.drawRRect(
      rr.deflate(0.5),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strong ? 1.5 : 1
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          stops: const [0, 0.35, 0.7, 1],
          colors: [
            for (final a in strong ? const [0.6, 0.6, 0.6, 0.6] : const [0.34, 0.12, 0.07, 0.18]) c.withValues(alpha: a),
          ],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(GlassPainter old) =>
      old.radius != radius || old.tone != tone || old.quality != quality || old.shadow != shadow || old.fill != fill;
}

/// Dokunulan noktada camın içinde beliren yumuşak ışık. Klavye odağı ve ekran
/// okuyucu için arkada gerçek bir [InkWell] çalışır.
class GlassTouch extends StatefulWidget {
  final BorderRadius borderRadius;
  final VoidCallback? onTap;
  final Widget? child;
  final double strength;
  const GlassTouch({super.key, required this.borderRadius, required this.onTap, this.child, this.strength = 0.16});

  @override
  State<GlassTouch> createState() => _GlassTouchState();
}

class _GlassTouchState extends State<GlassTouch> with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  Offset _at = Offset.zero;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: GlassMotion.press, reverseDuration: GlassMotion.release);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Future<void> _release() async {
    if (_c.value < 0.6) await _c.animateTo(1, duration: const Duration(milliseconds: 60)).orCancel.catchError((_) {});
    if (mounted) _c.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final child = widget.child ?? const SizedBox.expand();
    if (widget.onTap == null) return child;
    final still = evReduceMotion(context);
    return CustomPaint(
      foregroundPainter: _TouchLight(_c, () => _at, widget.borderRadius, widget.strength),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: widget.borderRadius,
          splashFactory: NoSplash.splashFactory,
          // Hareket azaltılmışsa ışık yerine sabit bir ton.
          highlightColor: still ? const Color(0x1FFFFFFF) : Colors.transparent,
          hoverColor: const Color(0x0AFFFFFF),
          focusColor: GlassColors.mint.withValues(alpha: 0.16),
          onTapDown:
              still
                  ? null
                  : (d) {
                    _at = d.localPosition;
                    _c.forward();
                  },
          onTapUp: still ? null : (_) => _release(),
          onTapCancel: still ? null : () => _c.reverse(),
          onTap: widget.onTap,
          child: child,
        ),
      ),
    );
  }
}

class _TouchLight extends CustomPainter {
  final Animation<double> a;
  final Offset Function() at;
  final BorderRadius radius;
  final double strength;
  _TouchLight(this.a, this.at, this.radius, this.strength) : super(repaint: a);

  @override
  void paint(Canvas canvas, Size size) {
    if (a.value == 0) return;
    final r = (size.shortestSide * 1.1).clamp(60.0, 170.0) * (0.75 + 0.25 * a.value);
    canvas.drawRRect(
      radius.toRRect(Offset.zero & size),
      Paint()
        ..shader = RadialGradient(
          colors: [Colors.white.withValues(alpha: strength * a.value), Colors.white.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: at(), radius: r)),
    );
  }

  @override
  bool shouldRepaint(_TouchLight old) => old.radius != radius || old.strength != strength;
}
