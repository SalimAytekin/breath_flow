import 'dart:ui';

import 'package:flutter/material.dart';

import 'glass_quality.dart';
import 'glass_surface.dart';
import 'glass_tokens.dart';

/// Yüzen çubuğun kalın camı: ana navigasyon ve oynatıcının kontrol paneli.
class GlassBar extends StatelessWidget {
  final BorderRadius radius;
  final Widget Function(BuildContext context, GlassQuality quality) builder;
  const GlassBar({super.key, required this.radius, required this.builder});

  /// Kalın cam: arkadaki renk yumuşar ve doygunlaşır, parlaklığı ise bastırılır.
  /// Böylece altından açık bir fotoğraf geçse de cam renk alır, etiketler okunur.
  static final ImageFilter _optics = ImageFilter.compose(
    outer: const ColorFilter.matrix([
      0.66, -0.12, -0.02, 0, 6, //
      -0.06, 0.60, -0.02, 0, 8, //
      -0.06, -0.12, 0.70, 0, 7, //
      0, 0, 0, 1, 0,
    ]),
    inner: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
  );

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: GlassQualityBuilder(
      builder: (context, q) {
        final bar = CustomPaint(painter: _BarPainter(radius, q), child: builder(context, q));
        if (q != GlassQuality.full) return bar;
        return CustomPaint(painter: _BarShadow(radius), child: ClipRRect(borderRadius: radius, child: BackdropFilter(filter: _optics, child: bar)));
      },
    ),
  );
}

class _BarShadow extends CustomPainter {
  final BorderRadius r;
  const _BarShadow(this.r);
  @override
  void paint(Canvas canvas, Size size) => GlassPainter.paintShadow(canvas, r.toRRect(Offset.zero & size), lift: 1.1);
  @override
  bool shouldRepaint(_BarShadow old) => old.r != r;
}

class _BarPainter extends CustomPainter {
  final BorderRadius r;
  final GlassQuality q;
  const _BarPainter(this.r, this.q);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rr = r.toRRect(rect);
    // Altından parlak bir fotoğraf geçse de etiketler okunsun: koyu taban.
    final base = switch (q) {
      GlassQuality.full => const Color(0x80192B22),
      GlassQuality.lite => const Color(0xF71C2D25),
      GlassQuality.solid => GlassColors.solid,
    };
    canvas.drawRRect(rr, Paint()..color = base);
    if (q == GlassQuality.solid) {
      GlassPainter.paintEdge(canvas, rr, rect, strong: true);
      return;
    }
    // Üstte toplanan, ortada kaybolan, altta zayıfça dönen ışık: dışbükey yüzey.
    canvas.drawRRect(
      rr,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0, 0.38, 0.72, 1],
          colors: [Color(0x22F0F5EF), Color(0x0EF0F5EF), Color(0x0AF0F5EF), Color(0x14F0F5EF)],
        ).createShader(rect),
    );
    GlassPainter.paintRim(canvas, rr, rect, k: 1.25, depth: 20);
    // Camın iç yüzeyindeki ikinci, çok zayıf yansıma: kalınlık hissi.
    GlassPainter.paintEdge(canvas, rr.deflate(3), rect.deflate(3), k: 0.2);
    GlassPainter.paintEdge(canvas, rr, rect, k: 1.15);
  }

  @override
  bool shouldRepaint(_BarPainter old) => old.r != r || old.q != q;
}
