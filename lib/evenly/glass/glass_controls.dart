import 'package:flutter/material.dart';

import '../theme/evenly_theme.dart';
import '../widgets/evenly_widgets.dart' show EvPressable, evReduceMotion;
import 'glass_motion.dart';
import 'glass_quality.dart';
import 'glass_surface.dart';
import 'glass_tokens.dart';

enum GlassButtonKind { primary, amber, quiet }

/// Ana eylem mint, ölçüm/kontrol amber, ikincil eylem yalın cam.
class GlassButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final GlassButtonKind kind;

  /// false: düğme yazısı kadar geniş.
  final bool expand;
  const GlassButton(this.label, {super.key, this.icon, this.onPressed, this.kind = GlassButtonKind.primary, this.expand = true});

  @override
  Widget build(BuildContext context) {
    final quiet = kind == GlassButtonKind.quiet;
    final fg = switch (kind) {
      GlassButtonKind.primary => GlassColors.onMint,
      GlassButtonKind.amber => GlassColors.onAmber,
      GlassButtonKind.quiet => EvenlyColors.text,
    };
    const br = BorderRadius.all(Radius.circular(EvenlySpace.buttonHeight / 2));
    final tap =
        onPressed == null
            ? null
            : () {
              if (!quiet) GlassHaptics.action();
              onPressed!();
            };
    return EvPressable(
      enabled: onPressed != null,
      scale: 0.97,
      child: Semantics(
        button: true,
        enabled: onPressed != null,
        child: Opacity(
          opacity: onPressed == null ? 0.45 : 1,
          child: GlassQualityBuilder(
            builder:
                (context, q) => CustomPaint(
                  painter:
                      quiet
                          ? GlassPainter(radius: br, quality: q, shadow: false)
                          : _FilledPainter(kind == GlassButtonKind.amber, q == GlassQuality.full),
                  child: GlassTouch(
                    borderRadius: br,
                    strength: quiet ? 0.16 : 0.32,
                    onTap: tap,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: quiet ? 50 : EvenlySpace.buttonHeight),
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: quiet ? 14 : 20, vertical: 10),
                        child: Row(
                          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (icon != null) ...[Icon(icon, size: 22, color: fg), const SizedBox(width: 8)],
                            Flexible(
                              child: Text(
                                label,
                                textAlign: TextAlign.center,
                                style: quiet ? GlassType.strong(14).copyWith(color: fg) : EvenlyText.button.copyWith(color: fg, height: 1.25),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
          ),
        ),
      ),
    );
  }
}

/// Mat dolgu: iki yakın ton ve üstte ince ışık. Parlama ve renkli hale yok.
class _FilledPainter extends CustomPainter {
  final bool amber;
  final bool shadow;
  const _FilledPainter(this.amber, this.shadow);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rr = RRect.fromRectAndRadius(rect, Radius.circular(size.height / 2));
    if (shadow) {
      canvas.drawRRect(
        rr.shift(const Offset(0, 5)).deflate(2),
        Paint()
          ..color = const Color(0x4D050B08)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
    }
    canvas.drawRRect(
      rr,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: amber ? const [GlassColors.amberTop, GlassColors.amberBottom] : const [GlassColors.mintTop, GlassColors.mintBottom],
        ).createShader(rect),
    );
    canvas.drawRRect(
      rr.deflate(0.75),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0, 0.42, 0.62, 1],
          colors: [Color(0x73FFFFFF), Color(0x0AFFFFFF), Color(0x0AFFFFFF), Color(0x47FFFFFF)],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_FilledPainter old) => old.amber != amber || old.shadow != shadow;
}

/// Metin bağlantısı: "Tümü (120) ›". Dokunma alanı en az 44 dp.
class GlassLink extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final IconData icon;
  const GlassLink(this.label, {super.key, required this.onTap, this.icon = Icons.chevron_right_rounded});

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: GlassTouch(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: GlassSpace.touch),
        child: Padding(
          padding: const EdgeInsets.only(left: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(child: Text(label, style: GlassType.strong(14).copyWith(color: GlassColors.mintText))),
              Icon(icon, size: 20, color: GlassColors.mintText),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Yuvarlak cam simge düğmesi (profil).
class GlassIconButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const GlassIconButton({super.key, required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    child: GlassPanel(
      tone: GlassTone.dark,
      radius: GlassSpace.touch / 2,
      shadow: false,
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: SizedBox.square(dimension: GlassSpace.touch, child: Icon(icon, size: 22, color: EvenlyColors.text)),
    ),
  );
}

/// Fotoğraf üstündeki oynat rozeti.
class GlassPlayBadge extends StatelessWidget {
  final double size;
  final Color color;
  const GlassPlayBadge({super.key, this.size = 30, this.color = GlassColors.mint});

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(shape: BoxShape.circle, color: color, border: Border.all(color: const Color(0x4DFFFFFF))),
    child: Icon(Icons.play_arrow_rounded, size: size * 0.62, color: GlassColors.onMint),
  );
}

/// Favori kalbi: eklenince kalp hafifçe büyüyüp yerine oturur ve bir halka
/// açılıp söner; çıkarılınca sessizce boşalır. İlk gösterimde hareket etmez.
class GlassFavoriteIcon extends StatefulWidget {
  final bool on;
  final Color color;
  const GlassFavoriteIcon({super.key, required this.on, required this.color});

  @override
  State<GlassFavoriteIcon> createState() => _GlassFavoriteIconState();
}

class _GlassFavoriteIconState extends State<GlassFavoriteIcon> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 460), value: 1);
  static final _scale = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0.8, end: 1.2).chain(CurveTween(curve: Curves.easeOutCubic)), weight: 45),
    TweenSequenceItem(tween: Tween(begin: 1.2, end: 1.0).chain(CurveTween(curve: Curves.easeInOut)), weight: 55),
  ]);

  @override
  void didUpdateWidget(GlassFavoriteIcon old) {
    super.didUpdateWidget(old);
    if (old.on == widget.on) return;
    if (widget.on && !evReduceMotion(context)) {
      _c.forward(from: 0);
    } else {
      _c.value = 1;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _HeartRing(_c, widget.color),
    child: ScaleTransition(
      scale: _scale.animate(_c),
      child: Icon(widget.on ? Icons.favorite_rounded : Icons.favorite_border_rounded, color: widget.on ? widget.color : EvenlyColors.text),
    ),
  );
}

class _HeartRing extends CustomPainter {
  final Animation<double> a;
  final Color color;
  _HeartRing(this.a, this.color) : super(repaint: a);

  @override
  void paint(Canvas canvas, Size s) {
    final t = a.value;
    if (t == 0 || t == 1) return;
    canvas.drawCircle(
      s.center(Offset.zero),
      s.width * (0.45 + 0.4 * Curves.easeOutCubic.transform(t)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2 * (1 - t) + 0.2
        ..color = color.withValues(alpha: 0.55 * (1 - t)),
    );
  }

  @override
  bool shouldRepaint(_HeartRing old) => old.color != color;
}

/// Süre öne çıkan bilgi satırı: "17 dk · 4 ana hareket · …".
class GlassMeta extends StatelessWidget {
  final String strong;
  final String rest;
  const GlassMeta({super.key, required this.strong, required this.rest});

  @override
  Widget build(BuildContext context) =>
      Text.rich(TextSpan(children: [TextSpan(text: strong, style: GlassType.strong(13)), TextSpan(text: ' · $rest')]), style: GlassType.soft);
}

/// İlerleme şeridi. [segments] verilirse her parça bir hafta; [groups] parçaların
/// fazıdır (fazlar arasında geniş boşluk), [current] bulunulan parça.
/// Değer değişince eski yerinden yenisine akar.
class GlassTrack extends StatelessWidget {
  /// 0..1
  final double value;
  final List<Object>? groups;
  final int? current;
  const GlassTrack({super.key, required this.value, this.groups, this.current});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 5,
    width: double.infinity,
    child: GlassReveal(value: value.clamp(0, 1).toDouble(), from: 0, builder: (_, v) => CustomPaint(painter: _TrackPainter(v, groups, current))),
  );
}

class _TrackPainter extends CustomPainter {
  final double value;
  final List<Object>? groups;
  final int? current;
  const _TrackPainter(this.value, this.groups, this.current);

  @override
  void paint(Canvas canvas, Size size) {
    final g = groups;
    final n = g?.length ?? 1;
    double gap(int i) => g == null || i == 0 ? 0 : (g[i] == g[i - 1] ? 3 : 9);
    var gaps = 0.0;
    for (var i = 0; i < n; i++) {
      gaps += gap(i);
    }
    final w = (size.width - gaps) / n;
    final on = Paint()..color = GlassColors.mint;
    var x = 0.0;
    for (var i = 0; i < n; i++) {
      x += gap(i);
      final rr = RRect.fromLTRBR(x, 0, x + w, size.height, Radius.circular(size.height / 2));
      canvas.drawRRect(rr, Paint()..color = i == current ? GlassColors.trackNow : GlassColors.trackOff);
      final f = (value * n - i).clamp(0.0, 1.0);
      if (f > 0) {
        canvas.save();
        canvas.clipRRect(rr);
        canvas.drawRRect(RRect.fromLTRBR(x, 0, x + w * f, size.height, Radius.circular(size.height / 2)), on);
        canvas.restore();
      }
      x += w;
    }
  }

  @override
  bool shouldRepaint(_TrackPainter old) => old.value != value || old.current != current || old.groups?.length != groups?.length;
}
