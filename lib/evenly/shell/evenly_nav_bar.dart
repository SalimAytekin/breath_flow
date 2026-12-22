import 'dart:ui' show ImageFilter, lerpDouble;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../glass/evenly_glass.dart';
import '../theme/evenly_theme.dart';
import '../widgets/evenly_widgets.dart' show evReduceMotion;

/// Yüzen cam alt menü. Altından içerik geçtiği için uygulamadaki tek gerçek
/// arka plan bulanıklığı buradadır; düşük güçlü cihazda opak cama döner.
///
/// Seçim göstergesi hedefe akar: önden giden kenar hızlı, arkadaki yavaştır.
class EvenlyNavBar extends StatefulWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  const EvenlyNavBar({super.key, required this.currentIndex, required this.onTap});

  static const _items = [
    (Icons.wb_sunny_outlined, Icons.wb_sunny_rounded, 'ev.nav.today'),
    (Icons.directions_run_outlined, Icons.directions_run_rounded, 'ev.nav.body'),
    (Icons.spa_outlined, Icons.spa_rounded, 'ev.nav.mind'),
    (Icons.insights_outlined, Icons.insights_rounded, 'ev.nav.progress'),
  ];

  static const double height = EvenlySpace.navHeight;

  /// Sistem çubuğunun üstünde kalan boşluk. iOS ana ekran çizgisi incedir,
  /// çubuk ona yaklaşabilir; Android düğmelerinin tamamen üstünde durur.
  static double gapFor(double safe, TargetPlatform platform) {
    if (safe <= 0) return 12;
    return platform == TargetPlatform.iOS ? (safe * 0.65).clamp(12.0, 24.0) : safe + 6;
  }

  @override
  State<EvenlyNavBar> createState() => _EvenlyNavBarState();
}

class _EvenlyNavBarState extends State<EvenlyNavBar> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: GlassMotion.nav, value: 1);
  late double _fromL = widget.currentIndex.toDouble(), _fromR = _fromL;

  double _edge(double from, bool leading) =>
      lerpDouble(from, widget.currentIndex, (leading ? Curves.easeOutQuint : Curves.easeInOutCubic).transform(_c.value))!;

  @override
  void didUpdateWidget(EvenlyNavBar old) {
    super.didUpdateWidget(old);
    if (old.currentIndex == widget.currentIndex) return;
    // Hareket sürerken yeni sekme seçilirse bulunduğu yerden devam eder.
    final right = old.currentIndex > (_fromL + _fromR) / 2;
    final t = _c.value;
    double at(double from, bool leading) => lerpDouble(from, old.currentIndex, (leading ? Curves.easeOutQuint : Curves.easeInOutCubic).transform(t))!;
    final l = at(_fromL, !right), r = at(_fromR, right);
    _fromL = l;
    _fromR = r;
    if (evReduceMotion(context)) {
      _c.value = 1;
    } else {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _tap(int i) {
    if (i != widget.currentIndex) GlassHaptics.selection();
    widget.onTap(i);
  }

  @override
  Widget build(BuildContext context) {
    final gap = EvenlyNavBar.gapFor(MediaQuery.viewPaddingOf(context).bottom, Theme.of(context).platform);
    const br = BorderRadius.all(Radius.circular(EvenlyNavBar.height / 2));
    return SizedBox(
      height: EvenlyNavBar.height + gap + 8,
      child: Stack(
        children: [
          // Menünün çevresinde içerik yumuşakça söner; metinler üst üste binmez.
          const Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0, 0.4, 0.8, 1],
                    colors: [Color(0x00121815), Color(0x80121815), Color(0xEB121815), Color(0xFA121815)],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            top: 8,
            height: EvenlyNavBar.height,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: RepaintBoundary(
                  child: GlassQualityBuilder(
                    builder: (context, q) {
                      final bar = CustomPaint(
                        painter: _BarPainter(br, q),
                        child: Padding(padding: const EdgeInsets.all(5), child: _items(context, q)),
                      );
                      if (q != GlassQuality.full) return bar;
                      return CustomPaint(
                        painter: const _BarShadow(br),
                        child: ClipRRect(borderRadius: br, child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18), child: bar)),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _items(BuildContext context, GlassQuality q) => LayoutBuilder(
    builder: (context, c) {
      final n = EvenlyNavBar._items.length, w = c.maxWidth / n;
      return Stack(
        children: [
          AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              final right = widget.currentIndex > (_fromL + _fromR) / 2;
              final l = _edge(_fromL, !right), r = _edge(_fromR, right);
              return Positioned(
                left: l * w,
                width: (r - l + 1) * w,
                top: 0,
                bottom: 0,
                child: CustomPaint(painter: _PillPainter(solid: q == GlassQuality.solid)),
              );
            },
          ),
          Row(
            children: [
              for (final (i, item) in EvenlyNavBar._items.indexed)
                Expanded(
                  child: _NavItem(icon: item.$1, activeIcon: item.$2, label: item.$3.tr(), selected: i == widget.currentIndex, onTap: () => _tap(i)),
                ),
            ],
          ),
        ],
      );
    },
  );
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _NavItem({required this.icon, required this.activeIcon, required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: true,
    label: label,
    excludeSemantics: true,
    onTap: onTap,
    child: GlassTouch(
      borderRadius: BorderRadius.circular(29),
      onTap: onTap,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: selected ? 1 : 0),
        duration: evReduceMotion(context) ? Duration.zero : const Duration(milliseconds: 260),
        curve: Curves.easeOut,
        builder: (context, t, _) {
          final color = Color.lerp(GlassColors.textSoft, GlassColors.mintText, t)!;
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Transform.scale(scale: 1 + 0.06 * t, child: Icon(selected ? activeIcon : icon, color: color, size: 24)),
              const SizedBox(height: 2),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(label, maxLines: 1, style: (selected ? GlassType.strong(12) : EvenlyText.small).copyWith(height: 1.3, color: color)),
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
}

class _BarShadow extends CustomPainter {
  final BorderRadius r;
  const _BarShadow(this.r);
  @override
  void paint(Canvas canvas, Size size) => canvas.drawRRect(
    r.toRRect(Offset.zero & size).shift(const Offset(0, 8)),
    Paint()
      ..color = const Color(0x66040806)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
  );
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
      GlassQuality.full => const Color(0xB81A2A22),
      GlassQuality.lite => const Color(0xF71C2D25),
      GlassQuality.solid => GlassColors.solid,
    };
    canvas.drawRRect(rr, Paint()..color = base);
    GlassPainter(radius: r, quality: q == GlassQuality.solid ? q : GlassQuality.lite, shadow: false).paint(canvas, size);
  }

  @override
  bool shouldRepaint(_BarPainter old) => old.r != r || old.q != q;
}

/// Seçim göstergesi: yeşile dönen ikinci bir cam katman.
class _PillPainter extends CustomPainter {
  final bool solid;
  const _PillPainter({required this.solid});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rr = RRect.fromRectAndRadius(rect, Radius.circular(size.height / 2));
    canvas.drawRRect(
      rr,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: solid ? const [Color(0xFF2F5240), Color(0xFF2F5240)] : const [Color(0x5C5E9A76), Color(0x73396B4C)],
        ).createShader(rect),
    );
    GlassPainter.paintEdge(canvas, rr, rect, strong: solid);
  }

  @override
  bool shouldRepaint(_PillPainter old) => old.solid != solid;
}
