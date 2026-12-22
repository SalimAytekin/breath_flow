import 'package:flutter/material.dart';

import '../assets/evenly_assets.dart';
import '../widgets/evenly_widgets.dart' show EvPressable;
import 'glass_quality.dart';
import 'glass_surface.dart';
import 'glass_tokens.dart';

/// Ekranın fotoğraflı ana kartı: fotoğraf kendi oranında durur, alt kenarı
/// karta erir; metin yüzün ve hareketin üstüne binmez.
///
/// Geçiş `ShaderMask` ile değil, doğrudan çizilen çarpma degradesiyle yapılır:
/// ek katman (saveLayer) açılmaz ve fotoğraf griye dönmez.
class GlassPhotoCard extends StatelessWidget {
  final AssetSlot slot;
  final Alignment alignment;
  final double photoAspect;

  /// Metnin başladığı ve geçişin başladığı yer (fotoğraf yüksekliğinin oranı).
  final double textFrom;
  final double fadeFrom;
  final VoidCallback onTap;

  /// Kart yüzeyinin ekran okuyucu etiketi; içerideki düğmeler ayrı okunur.
  final String semanticsLabel;

  /// Dokunma almayan metinler.
  final Widget text;

  /// Kendi dokunması olan düğmeler ve bağlantılar.
  final Widget actions;
  const GlassPhotoCard({
    super.key,
    required this.slot,
    this.alignment = Alignment.centerRight,
    this.photoAspect = 1.72,
    this.textFrom = 1,
    this.fadeFrom = 0.56,
    required this.onTap,
    required this.semanticsLabel,
    required this.text,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final br = BorderRadius.circular(GlassSpace.radiusHero);
    return EvPressable(
      scale: 0.99,
      child: LayoutBuilder(
        builder: (context, c) {
          final h = (c.maxWidth / photoAspect).roundToDouble();
          return GlassQualityBuilder(
            builder:
                (context, q) => CustomPaint(
                  painter: _CardShadow(br, q == GlassQuality.full),
                  foregroundPainter: _CardEdge(br, q == GlassQuality.solid, body: true),
                  child: ClipRRect(
                    borderRadius: br,
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: [0.55, 1],
                          colors: [GlassColors.photoBody, Color(0xFF1E3329)],
                        ),
                      ),
                      child: Stack(
                        children: [
                          Positioned(top: 0, left: 0, right: 0, height: h, child: ExcludeSemantics(child: _photo(h))),
                          Positioned.fill(
                            child: Semantics(button: true, label: semanticsLabel, child: GlassTouch(borderRadius: br, onTap: onTap, strength: 0.10)),
                          ),
                          Padding(
                            padding: EdgeInsets.fromLTRB(GlassSpace.inset, h * textFrom, GlassSpace.inset, 0),
                            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [IgnorePointer(child: text), actions]),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
          );
        },
      ),
    );
  }

  Widget _photo(double h) => Stack(
    fit: StackFit.expand,
    children: [
      EvenlyAssets.has(slot) ? SizedAssetImage(slot.path, alignment: alignment) : EvArt(slot),
      Positioned.fill(
        bottom: -1,
        child: DecoratedBox(
          decoration: BoxDecoration(
            backgroundBlendMode: BlendMode.multiply,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [fadeFrom, (1 + fadeFrom) / 2, 1],
              colors: const [Colors.white, Color(0xFF7F9C8B), Color(0xFF33503F)],
            ),
          ),
        ),
      ),
      Positioned(
        left: 0,
        right: 0,
        top: h * (1 + fadeFrom) / 2,
        bottom: -1, // alt kenarda dikiş çizgisi kalmasın
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0, 0.25, 0.5, 0.75, 0.97],
              colors: [
                for (final a in const [0.0, 0.16, 0.5, 0.84, 1.0]) GlassColors.photoBody.withValues(alpha: a),
              ],
            ),
          ),
        ),
      ),
    ],
  );
}

/// Fotoğrafın üstüne camla aynı ince ışık kenarı.
class GlassPhotoEdge extends StatelessWidget {
  final BorderRadius radius;
  const GlassPhotoEdge({super.key, required this.radius});
  @override
  Widget build(BuildContext context) =>
      IgnorePointer(child: CustomPaint(painter: _CardEdge(radius, MediaQuery.maybeHighContrastOf(context) ?? false)));
}

class _CardShadow extends CustomPainter {
  final BorderRadius r;
  final bool on;
  const _CardShadow(this.r, this.on);
  @override
  void paint(Canvas canvas, Size size) {
    if (!on) return;
    GlassPainter.paintShadow(canvas, r.toRRect(Offset.zero & size), lift: 1.2);
  }

  @override
  bool shouldRepaint(_CardShadow old) => old.on != on || old.r != r;
}

class _CardEdge extends CustomPainter {
  final BorderRadius r;
  final bool strong;

  /// Altı cam gövde mi (ana kart), yoksa yalnız fotoğraf mı.
  final bool body;
  const _CardEdge(this.r, this.strong, {this.body = false});
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rr = r.toRRect(rect);
    if (!strong) GlassPainter.paintRim(canvas, rr, rect, k: body ? 0.8 : 0.5);
    GlassPainter.paintEdge(canvas, rr, rect, strong: strong, k: 1.15);
  }

  @override
  bool shouldRepaint(_CardEdge old) => old.r != r || old.strong != strong;
}
