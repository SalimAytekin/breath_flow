import 'package:flutter/material.dart';

import '../widgets/evenly_widgets.dart' show EvPressable, evReduceMotion;
import 'glass_motion.dart';
import 'glass_photo.dart';
import 'glass_quality.dart';
import 'glass_surface.dart';
import 'glass_tokens.dart';
import 'package:breathe_flow/evenly/widgets/word_text.dart';

/// Tek cam yüzeyde birden çok satır. Her satıra ayrı kart açmak yerine aynı
/// türden öğeler bir yüzeyi paylaşır; aralarında yalnız ince bir çizgi var.
class GlassGroup extends StatelessWidget {
  final List<Widget> children;

  /// Ayırıcı çizginin soldan başladığı yer (metinle hizalı).
  final double dividerInset;
  const GlassGroup({super.key, required this.children, this.dividerInset = 82});

  @override
  Widget build(BuildContext context) => GlassPanel(
    padding: EdgeInsets.zero,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(GlassSpace.radiusCard),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: children.length > 1 ? 4 : 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, c) in children.indexed) ...[
              if (i > 0) Padding(padding: EdgeInsetsDirectional.only(start: dividerInset, end: 18), child: const _Hairline()),
              c,
            ],
          ],
        ),
      ),
    ),
  );
}

class _Hairline extends StatelessWidget {
  const _Hairline();
  @override
  Widget build(BuildContext context) => const SizedBox(
    height: 1,
    child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(colors: [Color(0x24EDF7F0), Color(0x0AEDF7F0)]))),
  );
}

/// Grup içindeki satır: solda küçük görsel, ortada ad ve bilgi, sağda işaret.
class GlassRow extends StatelessWidget {
  final Widget leading;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final String? semanticsLabel;
  final VoidCallback onTap;
  const GlassRow({
    super.key,
    required this.leading,
    required this.title,
    this.subtitle,
    this.trailing = const Icon(Icons.chevron_right_rounded, color: GlassColors.textSoft, size: 22),
    this.semanticsLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: semanticsLabel ?? [title, if (subtitle != null) subtitle!].join('. '),
    excludeSemantics: true,
    onTap: onTap,
    child: GlassTouch(
      borderRadius: BorderRadius.zero,
      strength: 0.10,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 72),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 16, 10),
          child: Row(
            children: [
              SizedBox.square(dimension: 52, child: leading),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    WordText(title, style: GlassType.strong(15).copyWith(height: 1.3)),
                    if (subtitle != null) ...[const SizedBox(height: 1), WordText(subtitle!, style: GlassType.soft)],
                  ],
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: 10), trailing!],
            ],
          ),
        ),
      ),
    ),
  );
}

/// Satırlardaki yuvarlatılmış küçük görsel.
class GlassThumb extends StatelessWidget {
  final Widget child;
  final double radius;
  const GlassThumb({super.key, required this.child, this.radius = 16});

  @override
  Widget build(BuildContext context) {
    final br = BorderRadius.circular(radius);
    return Stack(fit: StackFit.expand, children: [ClipRRect(borderRadius: br, child: child), GlassPhotoEdge(radius: br)]);
  }
}

/// Kutusuz öğe: temiz fotoğraf, altında ad ve bilgi.
class GlassPhotoTile extends StatelessWidget {
  final double width;
  final double photoHeight;
  final double radius;
  final String semanticsLabel;
  final VoidCallback onTap;
  final Widget photo;
  final Widget? badge;
  final Alignment badgeAt;
  final List<Widget> caption;
  const GlassPhotoTile({
    super.key,
    required this.width,
    required this.photoHeight,
    required this.radius,
    required this.semanticsLabel,
    required this.onTap,
    required this.photo,
    this.badge,
    this.badgeAt = Alignment.topLeft,
    required this.caption,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: semanticsLabel,
    excludeSemantics: true,
    onTap: onTap,
    child: SizedBox(
      width: width,
      child: EvPressable(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: photoHeight,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    GlassThumb(radius: radius, child: photo),
                    if (badge != null) Padding(padding: const EdgeInsets.all(12), child: Align(alignment: badgeAt, child: badge)),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              ...caption,
            ],
          ),
        ),
      ),
    ),
  );
}

/// Kaydırılabilir seçim şeridi: seçenekler tek cam ray üzerinde, seçim alt
/// menüdeki gibi yeşil bir cam olarak kayar.
class GlassChoiceRail<T> extends StatefulWidget {
  final List<(T, String, IconData?)> items;
  final T selected;
  final ValueChanged<T> onChanged;
  const GlassChoiceRail({super.key, required this.items, required this.selected, required this.onChanged});

  @override
  State<GlassChoiceRail<T>> createState() => _GlassChoiceRailState<T>();
}

class _GlassChoiceRailState<T> extends State<GlassChoiceRail<T>> {
  final _scroll = ScrollController();
  static const _icon = 24.0, _side = 15.0, _inset = 4.0;
  List<double> _left = const [], _width = const [];
  double _view = 0;
  bool _placed = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  int get _index => widget.items.indexWhere((i) => i.$1 == widget.selected).clamp(0, widget.items.length - 1);

  void _measure(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final left = <double>[], width = <double>[];
    var x = 0.0;
    for (final (_, label, icon) in widget.items) {
      final p = TextPainter(
        text: TextSpan(text: label, style: GlassType.strong(14)),
        textDirection: Directionality.of(context),
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      final w = p.width.ceilToDouble() + 1 + _side * 2 + (icon == null ? 0 : _icon);
      p.dispose();
      left.add(x);
      width.add(w);
      x += w;
    }
    _left = left;
    _width = width;
  }

  void _reveal({required bool animate}) {
    if (!mounted || !_scroll.hasClients) return;
    final i = _index;
    final to = (GlassSpace.page + _inset + _left[i] + _width[i] / 2 - _view / 2).clamp(0.0, _scroll.position.maxScrollExtent);
    if (animate) {
      _scroll.animateTo(to, duration: GlassMotion.nav, curve: Curves.easeOutCubic);
    } else {
      _scroll.jumpTo(to);
    }
  }

  @override
  void didUpdateWidget(GlassChoiceRail<T> old) {
    super.didUpdateWidget(old);
    if (old.selected == widget.selected) return;
    final still = evReduceMotion(context);
    WidgetsBinding.instance.addPostFrameCallback((_) => _reveal(animate: !still));
  }

  @override
  Widget build(BuildContext context) {
    _measure(context);
    final h = (MediaQuery.textScalerOf(context).scale(20) + 24).clamp(46.0, 80.0);
    final still = evReduceMotion(context);
    final br = BorderRadius.circular(h / 2 + 4);
    if (!_placed) {
      _placed = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _reveal(animate: false));
    }
    return LayoutBuilder(
      builder: (context, c) {
        _view = c.maxWidth;
        final i = _index;
        // Rayın kendisi kayar ve ekran kenarında kesilir: devamı olduğu görünür.
        return SingleChildScrollView(
          controller: _scroll,
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          padding: const EdgeInsets.symmetric(horizontal: GlassSpace.page),
          child: GlassPanel(
            borderRadius: br,
            padding: const EdgeInsets.all(_inset),
            child: SizedBox(
              height: h,
              width: _left.last + _width.last,
              child: Stack(
                children: [
                  AnimatedPositioned(
                    duration: still ? Duration.zero : const Duration(milliseconds: 340),
                    curve: Curves.easeOutCubic,
                    left: _left[i],
                    width: _width[i],
                    top: 0,
                    bottom: 0,
                    child: GlassQualityBuilder(builder: (context, q) => CustomPaint(painter: GlassPillPainter(solid: q == GlassQuality.solid))),
                  ),
                  Row(
                    children: [for (final (n, item) in widget.items.indexed) SizedBox(width: _width[n], height: h, child: _option(item, n == i, h))],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _option((T, String, IconData?) item, bool on, double h) {
    void tap() {
      if (!on) GlassHaptics.selection();
      widget.onChanged(item.$1);
    }

    final color = on ? GlassColors.mintText : GlassColors.textSoft;
    return Semantics(
      button: true,
      selected: on,
      label: item.$2,
      excludeSemantics: true,
      onTap: tap,
      child: GlassTouch(
        borderRadius: BorderRadius.circular(h / 2),
        onTap: tap,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (item.$3 != null) ...[Icon(item.$3, size: 18, color: color), const SizedBox(width: _icon - 18)],
            Text(item.$2, maxLines: 1, softWrap: false, style: GlassType.strong(14).copyWith(color: color)),
          ],
        ),
      ),
    );
  }
}

/// Seçim göstergesi: yeşile dönen ikinci bir cam katman. Işık alt kenarda
/// toplanır; alt menü ve seçim şeridi aynısını kullanır.
class GlassPillPainter extends CustomPainter {
  final bool solid;
  const GlassPillPainter({required this.solid});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rr = RRect.fromRectAndRadius(rect, Radius.circular(size.height / 2));
    if (solid) {
      canvas.drawRRect(rr, Paint()..color = const Color(0xFF2F5240));
      GlassPainter.paintEdge(canvas, rr, rect, strong: true);
      return;
    }
    // Yeşil cam: üstü koyu, ışık alt kenarda toplanır (camın içinden geçen ışık).
    canvas.drawRRect(
      rr,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0, 0.45, 1],
          colors: [Color(0xB3365F45), Color(0xB32F553D), Color(0xB33F7552)],
        ).createShader(rect),
    );
    canvas.drawRRect(
      rr,
      Paint()
        ..shader = RadialGradient(
          colors: [GlassColors.mint.withValues(alpha: 0.20), GlassColors.mint.withValues(alpha: 0)],
        ).createShader(Rect.fromCenter(center: rect.bottomCenter, width: rect.width * 1.1, height: rect.height * 1.3)),
    );
    GlassPainter.paintRim(canvas, rr, rect, tint: const Color(0xFFB4F0C8), k: 1.5, depth: 18);
    GlassPainter.paintEdge(canvas, rr, rect, k: 1.1);
  }

  @override
  bool shouldRepaint(GlassPillPainter old) => old.solid != solid;
}

/// Yatay şeritte aynı yükseklikte duran, altı yazılı görsellerin yazı payı:
/// en uzun ad kaç satırsa o kadar; boş yer bırakmaz, taşmaz.
double glassTextHeight(BuildContext context, Iterable<(String, TextStyle)> texts, double width, {int maxLines = 2}) {
  var h = 0.0;
  for (final (s, style) in texts) {
    final p = TextPainter(
      text: TextSpan(text: s, style: DefaultTextStyle.of(context).style.merge(style)),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: maxLines,
    )..layout(maxWidth: width);
    if (p.height > h) h = p.height;
    p.dispose();
  }
  return h.ceilToDouble();
}

/// Metinlerdeki en uzun kelimenin genişliği: öğe bundan dar olursa kelime bölünür.
double glassWordWidth(BuildContext context, Iterable<String> texts, TextStyle style) {
  var w = 0.0;
  for (final word in {for (final t in texts) ...t.split(' ')}) {
    final p = TextPainter(
      text: TextSpan(text: word, style: DefaultTextStyle.of(context).style.merge(style)),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    if (p.width > w) w = p.width;
    p.dispose();
  }
  return w.ceilToDouble() + 1;
}
