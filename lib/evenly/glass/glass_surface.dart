import 'dart:math' as math;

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
    // Odak dışı ışık kümeleri: eğik elipsler, kenarları tamamen sönük. Biri
    // sol üstten gelen ana ışık, ötekiler onun yankısı; aralar koyu kalır.
    void light(double x, double y, double rx, double ry, double turn, Color c, double alpha) {
      canvas.save();
      canvas.translate(size.width * x, size.height * y);
      canvas.rotate(turn);
      canvas.scale(1, ry / rx);
      final radius = size.width * rx;
      canvas.drawCircle(
        Offset.zero,
        radius,
        Paint()
          ..shader = RadialGradient(
            colors: [
              for (final k in const [1.0, 0.78, 0.38, 0.1, 0.0]) c.withValues(alpha: alpha * k),
            ],
            stops: const [0, 0.25, 0.55, 0.8, 1],
          ).createShader(Rect.fromCircle(center: Offset.zero, radius: radius)),
      );
      canvas.restore();
    }

    canvas.clipRect(r);
    light(0.0, 0.03, 0.95, 0.62, 0.5, GlassColors.glow, GlassColors.glowPeak);
    light(0.62, 0.02, 0.55, 0.24, -0.35, GlassColors.glow, 0.26);
    light(-0.02, 0.33, 0.55, 0.42, 0.9, GlassColors.glowDeep, 0.62);
    light(1.02, 0.24, 0.62, 0.5, 0.3, GlassColors.shade, 0.62);
    light(0.98, 0.52, 0.42, 0.62, 0.5, GlassColors.glowDeep, 0.40);
    light(0.5, 0.76, 0.62, 0.3, -0.4, GlassColors.glowDeep, 0.55);
    light(0.02, 0.97, 0.6, 0.42, -0.3, GlassColors.glowDeep, 0.66);
  }

  @override
  bool shouldRepaint(_AtmospherePainter old) => false;
}

enum GlassTone { clear, mint, amber, dark }

/// Temel cam yüzey.
///
/// Arkasını bulanıklaştırmaz: zemin zaten yumuşak bir degrade olduğu için
/// bulanıklık aynı pikselleri üretir, yalnız maliyet ekler. Cam duygusu yarı
/// saydam gövde, yönlü ince kenar, kenarın içinde toplanan ışık ve gölgeyle gelir.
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
  const GlassPainter({required this.radius, this.tone = GlassTone.clear, required this.quality, this.shadow = true});

  /// Yüzeyin üst ve alt dolgusu. Bilerek çok az: camın gövdesi arkasındaki
  /// zemindir, onu cam yapan kenarında toplanan ışıktır.
  static (Color, Color) fillOf(GlassTone t) => switch (t) {
    GlassTone.clear => (const Color(0x12F1F5EF), const Color(0x0AEAF2EC)),
    GlassTone.mint => (const Color(0x17DDF2E4), const Color(0x0EBFE3CC)),
    GlassTone.amber => (const Color(0x1AF3D9B8), const Color(0x0EE0B484)),
    GlassTone.dark => (const Color(0xB81C1D1A), const Color(0xD1151714)),
  };

  /// Sol üstten camın içine düşen ışık.
  static Color sheenOf(GlassTone t) => switch (t) {
    GlassTone.clear => const Color(0x0FEAF6EE),
    GlassTone.mint => const Color(0x3879B892),
    GlassTone.amber => const Color(0x3ACB955A),
    GlassTone.dark => const Color(0x0FF6F1E8),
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
    if (shadow && quality == GlassQuality.full) paintShadow(canvas, rr, hollow: true);
    if (quality == GlassQuality.solid) {
      canvas.drawRRect(rr, Paint()..color = solidOf(tone));
    } else {
      final (a, b) = fillOf(tone);
      canvas.drawRRect(
        rr,
        Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [a, b]).createShader(rect),
      );
      final c = sheenOf(tone);
      final reach = (rect.width * 0.75).clamp(60.0, 330.0);
      canvas.drawRRect(
        rr,
        Paint()
          ..shader = RadialGradient(
            colors: [c, c.withValues(alpha: c.a * 0.42), c.withValues(alpha: 0)],
            stops: const [0, 0.42, 1],
          ).createShader(Rect.fromCircle(center: rect.topLeft + Offset(rect.width * 0.1, 0), radius: reach)),
      );
      paintRim(canvas, rr, rect, tint: rimOf(tone));
    }
    paintEdge(canvas, rr, rect, amber: tone == GlassTone.amber, strong: quality == GlassQuality.solid);
  }

  static Color rimOf(GlassTone t) => switch (t) {
    GlassTone.mint => const Color(0xFFC9F0D6),
    GlassTone.amber => const Color(0xFFF6D6AC),
    _ => const Color(0xFFEDF5EF),
  };

  /// İki katman: yüzeyin hemen altındaki temas gölgesi ve yumuşak uzak gölge.
  /// [hollow]: yarı saydam yüzeyde gölge camın içinden görünmesin.
  static void paintShadow(Canvas canvas, RRect rr, {bool hollow = false, double lift = 1}) {
    if (hollow) {
      canvas.save();
      canvas.clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(rr.outerRect.inflate(56))
          ..addRRect(rr),
      );
    }
    canvas.drawRRect(
      rr.shift(Offset(0, 12 * lift)).deflate(4),
      Paint()
        ..color = const Color(0x57040A07)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 13 * lift),
    );
    canvas.drawRRect(
      rr.shift(const Offset(0, 1.5)),
      Paint()
        ..color = const Color(0x4D030806)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5),
    );
    if (hollow) canvas.restore();
  }

  /// Işığın çevre boyunca dağılımı: sol üst köşede en güçlü, sağ altta (ışığın
  /// camdan çıktığı yer) ikinci, diğer iki köşede en zayıf. Açılar köşelere göre
  /// hesaplandığı için ince haplarda da büyük kartlarda da aynı yerdedir.
  static Shader _around(Rect rect, Color c, {double k = 1}) {
    final t = math.atan2(rect.height, rect.width) / (2 * math.pi);
    return SweepGradient(
      colors: [
        for (final a in const [0.16, 0.62, 0.30, 0.12, 0.26, 1.0, 0.56, 0.20, 0.16]) c.withValues(alpha: (a * k).clamp(0, 1)),
      ],
      stops: [0, t, 0.25, 0.5 - t, 0.5, 0.5 + t, 0.75, 1 - t, 1],
    ).createShader(rect);
  }

  /// Kenarın iç tarafında yumuşayan ışık: camın kalınlığı. Bulanıklık değil, iki
  /// düz degrade (üst–alt, sol–sağ); köşelerde toplanır, adım adım çizgi yapmaz.
  static void paintRim(Canvas canvas, RRect rr, Rect rect, {Color tint = const Color(0xFFEDF5EF), double k = 1, double? depth}) {
    final d = depth ?? (rect.shortestSide * 0.24).clamp(8.0, 20.0);
    Shader band(double length, double near, double far, Alignment from, Alignment to) {
      final e = (d / length).clamp(0.0, 0.5);
      return LinearGradient(
        begin: from,
        end: to,
        stops: [0, e * 0.35, e, 1 - e, 1 - e * 0.35, 1],
        colors: [
          for (final a in [near, near * 0.36, 0.0, 0.0, far * 0.36, far]) tint.withValues(alpha: (a * k).clamp(0, 1)),
        ],
      ).createShader(rect);
    }

    canvas.drawRRect(rr, Paint()..shader = band(rect.height, 0.13, 0.085, Alignment.topCenter, Alignment.bottomCenter));
    canvas.drawRRect(rr, Paint()..shader = band(rect.width, 0.085, 0.055, Alignment.centerLeft, Alignment.centerRight));
  }

  /// Camın kesik kenarı: tek piksellik, yönlü yansıma.
  static void paintEdge(Canvas canvas, RRect rr, Rect rect, {bool amber = false, bool strong = false, double k = 1}) {
    final c = amber ? const Color(0xFFF6D6AC) : const Color(0xFFEDF7F0);
    final p =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = strong ? 1.5 : 1;
    if (strong) {
      p.color = c.withValues(alpha: 0.6);
    } else {
      p.shader = _around(rect, c, k: 0.52 * k);
    }
    canvas.drawRRect(rr.deflate(0.5), p);
  }

  @override
  bool shouldRepaint(GlassPainter old) => old.radius != radius || old.tone != tone || old.quality != quality || old.shadow != shadow;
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
