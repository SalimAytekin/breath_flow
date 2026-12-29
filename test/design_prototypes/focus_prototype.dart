import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:breathe_flow/evenly/glass/evenly_glass.dart';
import 'package:breathe_flow/evenly/theme/evenly_theme.dart';
import 'package:breathe_flow/evenly/widgets/evenly_widgets.dart';
import 'package:flutter/material.dart';

/// Odak bölgesi sorusunun TASLAĞI: yalnız görüntü üretir, uygulamaya girmez.
///
/// Figür karesi 860 × 1820 mm'yi gösterir; [Spot] vücuttaki yeri mm olarak verir
/// (x: ortadan sağa, z: yerden yukarı).
class Spot {
  final String name;
  final double x, z;

  /// Etiket solda mı, ve yüksekliği (mm; verilmezse kasın hizası).
  final bool left;
  final double? at;
  const Spot(this.name, this.x, this.z, {this.left = false, this.at});
}

class FocusPrototype extends StatelessWidget {
  final ui.Image figure;

  /// Ekranda 1 metrenin boyu ve ekranın ortasına gelen nokta (mm).
  final double meter, cx, cz;
  final List<Spot> spots;
  final Set<String> selected;
  final (String, String, int?, int?)? card;

  /// Seçili hâlin figürü [figure] üstünde ne kadar belirdi; hareketli taslak için ara değerler.
  final ui.Image? lit;

  final double glow, labels, cardIn, mid;

  /// "Döndürmek için kaydır" yazısı ne kadar görünüyor.
  final double hint;

  /// Dokunulan yer ve dalganın ilerlemesi.
  final (Spot, double)? tap;

  /// Kaydıran parmak: ekrandaki yeri (oran) ve görünürlüğü.
  final (Offset, double)? finger;
  const FocusPrototype({
    super.key,
    required this.figure,
    required this.meter,
    this.cx = 0,
    required this.cz,
    required this.spots,
    this.selected = const {},
    this.card,
    this.lit,
    this.glow = 1,
    this.labels = 1,
    this.cardIn = 1,
    this.mid = 0.60,
    this.hint = 0,
    this.tap,
    this.finger,
  });

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top + EvPage.barHeight;
    return EvPage(
      title: '',
      behindBar: true,
      actions: [Padding(padding: const EdgeInsets.only(right: 12), child: Text('2 / 8', style: GlassType.soft))],
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (card case final c?)
            Opacity(
              opacity: cardIn.clamp(0, 1),
              child: ClipRect(
                child: Align(
                  alignment: Alignment.topCenter,
                  heightFactor: cardIn.clamp(0, 1),
                  child: Padding(padding: const EdgeInsets.only(bottom: 12), child: _Card(c)),
                ),
              ),
            ),
          EvButton(selected.isEmpty ? 'Dengeli çalışayım' : 'Devam', onPressed: () {}),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth, h = box.maxHeight, zoom = ((meter - 395) / 245).clamp(0.0, 1.0);
          final px = meter / 1000;
          Offset at(double x, double z) => Offset(w / 2 + (x - cx) * px, h * mid - (z - cz) * px);
          final fig = Rect.fromLTWH(at(-430, 0).dx, at(0, 1715).dy, 860 * px, 1820 * px);
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(center: Alignment(0, mid * 2 - 1.15), radius: 0.95, colors: const [Color(0x553F7D66), Color(0x00000000)]),
                  ),
                ),
              ),
              Positioned.fill(
                child: ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback:
                      (r) => LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: const [Color(0x00FFFFFF), Color(0xFFFFFFFF), Color(0xFFFFFFFF), Color(0x00FFFFFF)],
                        stops: [
                          (top + 84 + 16 * zoom) / h,
                          (top + 112 + 46 * zoom) / h,
                          0.80 - 0.03 * cardIn * (card == null ? 0 : 1),
                          0.95 - 0.01 * cardIn * (card == null ? 0 : 1),
                        ],
                      ).createShader(r),
                  child: Stack(
                    children: [
                      Positioned.fromRect(rect: fig, child: RawImage(image: figure, fit: BoxFit.fill, filterQuality: FilterQuality.high)),
                      if (lit != null && glow > 0)
                        Positioned.fromRect(
                          rect: fig,
                          child: RawImage(image: lit, opacity: AlwaysStoppedAnimation(glow), fit: BoxFit.fill, filterQuality: FilterQuality.high),
                        ),
                    ],
                  ),
                ),
              ),
              Positioned.fill(
                child: CustomPaint(
                  painter: _Leads(labels, tap == null ? null : (at(tap!.$1.x, tap!.$1.z), tap!.$2), [
                    for (final s in spots) (at(s.x, s.z), _edge(s, w), at(0, s.at ?? s.z).dy, selected.contains(s.name)),
                  ]),
                ),
              ),
              for (final s in spots)
                Positioned(
                  left: s.left ? 16 : null,
                  right: s.left ? null : 16,
                  top: at(0, s.at ?? s.z).dy - 22,
                  child: Opacity(opacity: labels, child: _Label(s.name, on: selected.contains(s.name))),
                ),
              Positioned(
                key: const ValueKey('title'),
                left: EvenlySpace.page,
                right: EvenlySpace.page,
                top: top,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const GlassTrack(value: 2 / 8),
                    const SizedBox(height: 22),
                    Text('Özellikle odaklanmak istediğin bölgeyi seç', style: GlassType.hero),
                    const SizedBox(height: 4),
                    Text(selected.isEmpty ? 'En fazla 3 bölge seçebilirsin.' : '${selected.length} / 3 bölge seçildi', style: GlassType.body),
                  ],
                ),
              ),
              if (hint > 0) Positioned(left: 0, right: 0, bottom: h * 0.125, child: Opacity(opacity: hint, child: const _Hint())),
              if (finger case (final o, final v) when v > 0)
                Positioned(
                  left: o.dx * w - 26,
                  top: o.dy * h - 26,
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.30 * v),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.65 * v), width: 1.5),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  static double _edge(Spot s, double w) => s.left ? 16 + _Label.width(s.name) : w - 16 - _Label.width(s.name);
}

/// Figür parmakla döner; arka taraftaki bölgeler böyle gelir.
class _Hint extends StatelessWidget {
  const _Hint();
  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      padding: const EdgeInsets.fromLTRB(14, 9, 18, 9),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), color: const Color(0xD0142620)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.threesixty_rounded, color: EvenlyColors.text, size: 22),
          const SizedBox(width: 8),
          Text('Döndürmek için kaydır', style: GlassType.body),
        ],
      ),
    ),
  );
}

class _Label extends StatelessWidget {
  final String name;
  final bool on;
  const _Label(this.name, {this.on = false});

  static double width(String s) => (TextPainter(text: TextSpan(text: s, style: GlassType.strong(16)), textDirection: TextDirection.ltr)..layout()).width + 32;

  @override
  Widget build(BuildContext context) => Container(
    height: 44,
    alignment: Alignment.center,
    padding: EdgeInsets.symmetric(horizontal: on ? 14 : 16),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(22),
      gradient:
          on ? const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [GlassColors.mintTop, GlassColors.mintBottom]) : null,
      color: on ? null : const Color(0xB8182C25),
      border: Border.all(color: on ? const Color(0x66FFFFFF) : const Color(0x38FFFFFF)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(name, style: GlassType.strong(16).copyWith(color: on ? GlassColors.onMint : EvenlyColors.text)),
        if (on) ...[const SizedBox(width: 5), const Icon(Icons.check_rounded, size: 19, color: GlassColors.onMint)],
      ],
    ),
  );
}

class _Leads extends CustomPainter {
  final double alpha;
  final (Offset, double)? tap;
  final List<(Offset, double, double, bool)> to;
  const _Leads(this.alpha, this.tap, this.to);
  @override
  void paint(Canvas c, Size s) {
    if (tap case (final o, final v) when v > 0 && v < 1) {
      c.drawCircle(o, 14 + 26 * v, Paint()..color = Colors.white.withValues(alpha: 0.38 * (1 - v)));
      c.drawCircle(o, 13, Paint()..color = Colors.white.withValues(alpha: 0.55 * (1 - v)));
    }
    if (alpha <= 0.01) return;
    c.saveLayer(null, Paint()..color = Color.fromRGBO(0, 0, 0, alpha));
    for (final (dot, x, y, on) in to) {
      final col = on ? GlassColors.mint : const Color(0xB3FFFFFF);
      final p =
          Paint()
            ..color = col.withValues(alpha: on ? 1 : 0.45)
            ..strokeWidth = on ? 1.6 : 1.1;
      final from = Offset(x, y), d = dot - from;
      if (d.distance > 8) c.drawLine(from, dot - d / d.distance * 5, p);
      c.drawCircle(dot, on ? 5 : 3.6, Paint()..color = on ? Colors.white : col);
      c.drawCircle(dot, on ? 9 : 7, Paint()..color = col.withValues(alpha: 0.22));
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_Leads old) => true;
}

/// Seçimin plandaki karşılığı.
class _Card extends StatelessWidget {
  final (String, String, int?, int?) d;
  const _Card(this.d);
  @override
  Widget build(BuildContext context) {
    final (title, note, from, to) = d;
    // Boyu hep aynı: ikinci bölge seçilince figür yerinden oynamasın.
    return GlassPanel(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: SizedBox(
        height: 118,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(title, style: GlassType.strong(17))),
                if (from != null && to != null) ...[
                  Text('$from', style: GlassType.strong(17).copyWith(color: GlassColors.textSoft)),
                  const Padding(padding: EdgeInsets.symmetric(horizontal: 6), child: Icon(Icons.arrow_forward_rounded, size: 18, color: GlassColors.textSoft)),
                  Text('$to set', style: GlassType.strong(21).copyWith(color: GlassColors.mintText)),
                ] else
                  const Icon(Icons.trending_up_rounded, color: GlassColors.mintText, size: 24),
              ],
            ),
            if (from != null && to != null) ...[
              const SizedBox(height: 12),
              SizedBox(height: 10, child: CustomPaint(size: const Size(double.infinity, 10), painter: _Sets(from, to))),
              const SizedBox(height: 12),
            ] else
              const SizedBox(height: 6),
            Text(note, style: GlassType.body),
          ],
        ),
      ),
    );
  }
}

class _Sets extends CustomPainter {
  final int from, to;
  const _Sets(this.from, this.to);
  @override
  void paint(Canvas c, Size s) {
    const gap = 4.0;
    final w = (s.width - gap * (to - 1)) / to;
    for (var i = 0; i < to; i++) {
      c.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(i * (w + gap), 0, w, s.height), const Radius.circular(3)),
        Paint()..color = i < from ? const Color(0x66A9C7B8) : GlassColors.mint,
      );
    }
  }

  @override
  bool shouldRepaint(_Sets old) => false;
}

/// "Planın hazır": fotoğrafın yerinde kişinin figürü, seçtiği yer yanıyor.
class FocusPlanPrototype extends StatelessWidget {
  final ui.Image figure;
  const FocusPlanPrototype({super.key, required this.figure});

  @override
  Widget build(BuildContext context) {
    const px = 0.62;
    Widget row(IconData i, String a, String b, {bool mark = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(padding: const EdgeInsets.only(top: 1), child: Icon(i, color: mark ? GlassColors.amber : GlassColors.mint, size: 22)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [Text(a, style: GlassType.soft), const SizedBox(height: 1), Text(b, style: GlassType.strong(16))],
            ),
          ),
        ],
      ),
    );
    return EvPage(
      title: '',
      behindBar: true,
      bottom: EvButton('İlk antrenmana başla', onPressed: () {}),
      child: LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth, top = math.min(470.0, box.maxHeight * 0.52);
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: top + 40,
                child: ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback:
                      (r) => const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFFFFFFF), Color(0xFFFFFFFF), Color(0x00FFFFFF)],
                        stops: [0, 0.66, 0.96],
                      ).createShader(r),
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      gradient: RadialGradient(center: Alignment(0.35, -0.2), radius: 0.9, colors: [Color(0x664B927A), Color(0x00000000)]),
                    ),
                    child: Stack(
                      clipBehavior: Clip.hardEdge,
                      children: [
                        Positioned(
                          left: w * 0.63 - 430 * px,
                          top: 26,
                          width: 860 * px,
                          height: 1820 * px,
                          child: RawImage(image: figure, fit: BoxFit.fill, filterQuality: FilterQuality.high),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: EvenlySpace.page,
                right: EvenlySpace.page,
                top: top - 34,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Planın hazır', style: GlassType.greeting),
                    const SizedBox(height: 14),
                    Text('İlk antrenmanın', style: GlassType.strong(15).copyWith(color: GlassColors.mintText)),
                    const SizedBox(height: 2),
                    Text('Üst vücut', style: GlassType.hero),
                    Text('Göğüs, sırt ve kollar', style: GlassType.body),
                    const SizedBox(height: 26),
                    Text('Cevapların planda', style: GlassType.section),
                    const SizedBox(height: 4),
                    row(Icons.adjust_rounded, 'Odağın: göğüs', 'Göğsüne haftada 10 yerine 13 set', mark: true),
                    row(Icons.schedule_rounded, '45 dakika', 'Seansın uzamaz, setler yer değiştirir.'),
                    row(Icons.calendar_today_rounded, 'Haftada 3 gün', 'Pzt, Çar, Cum'),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
