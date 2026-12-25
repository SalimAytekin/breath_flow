import 'dart:io';
import 'dart:ui' as ui;

import 'package:breathe_flow/evenly/glass/evenly_glass.dart';
import 'package:breathe_flow/evenly/theme/evenly_theme.dart';
import 'package:flutter/material.dart';

/// "Heykelin" önerisi: antrenman yaptıkça taşın içinden çıkan beden.
/// Yalnız tasarım denemesidir, uygulamaya girmez. Görseller docs/design/heykel.
const statueDir = 'docs/design/heykel';

/// Taş atölyesi: yazı üstte, heykel altında; kenarları sayfaya karışır.
class StatueStage extends StatelessWidget {
  final String image;
  final double height;

  /// Etiket: adı, sayısı, gösterdiği yer, kendi yeri (0–1), geride mi.
  final List<(String, String, Offset, Offset, bool)> labels;

  /// Heykele yaklaşma (sahnenin ortasına göre).
  final double zoom;
  const StatueStage(this.image, {super.key, required this.height, this.labels = const [], this.zoom = 1.22});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width, h = height;
    const centre = Offset(0.5, 0.56);
    Offset at(Offset f) => Offset(f.dx * w, f.dy * h);
    Offset near(Offset f) => at(centre + (f - centre) * zoom);
    return SizedBox(
      height: h,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: ShaderMask(
              blendMode: BlendMode.dstIn,
              shaderCallback:
                  (r) => const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x00000000), Color(0xFF000000), Color(0xFF000000), Color(0x00000000)],
                    stops: [0, 0.16, 0.88, 1],
                  ).createShader(r),
              child: ClipRect(child: Transform.scale(scale: zoom, alignment: Alignment(0, centre.dy * 2 - 1), child: Image.file(File('$statueDir/$image.jpg'), fit: BoxFit.cover))),
            ),
          ),
          Positioned.fill(child: CustomPaint(painter: _Leads([for (final l in labels) (near(l.$3), at(l.$4), l.$5)]))),
          for (final l in labels)
            Positioned(
              left: at(l.$4).dx,
              top: at(l.$4).dy,
              child: FractionalTranslation(translation: const Offset(-0.5, -0.5), child: _Label(l.$1, l.$2, behind: l.$5)),
            ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String name, value;
  final bool behind;
  const _Label(this.name, this.value, {required this.behind});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: const Color(0xCC14251C),
      borderRadius: BorderRadius.circular(13),
      border: Border.all(color: behind ? GlassColors.amber : const Color(0x55CDF3DA), width: behind ? 1.4 : 1),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [Text(name, style: GlassType.strong(13)), Text(value, style: GlassType.soft.copyWith(fontSize: 12, height: 1.25, color: behind ? GlassColors.amber : null))],
      ),
    ),
  );
}

class _Leads extends CustomPainter {
  final List<(Offset, Offset, bool)> lines;
  const _Leads(this.lines);

  @override
  void paint(Canvas canvas, Size size) {
    for (final (a, b, behind) in lines) {
      final c = behind ? GlassColors.amber : const Color(0xCCCDF3DA);
      canvas.drawLine(a, b, Paint()..color = c.withValues(alpha: 0.75)..strokeWidth = 1.2);
      canvas.drawCircle(a, 3.4, Paint()..color = c);
    }
  }

  @override
  bool shouldRepaint(_Leads old) => false;
}

/// İlerleme'nin başı: adı, sahne, altında bu hafta ve sıradaki.
class StatueProgress extends StatelessWidget {
  final String image, overline, title, line;
  final List<(String, String, Offset, Offset, bool)> labels;
  final int done, goal;
  final String next;
  final double value;
  final bool turn;
  const StatueProgress({
    super.key,
    required this.image,
    this.overline = 'Heykelin',
    required this.title,
    required this.line,
    this.labels = const [],
    this.done = 0,
    this.goal = 3,
    required this.next,
    required this.value,
    this.turn = true,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 44, 20, 0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [Text(overline, style: GlassType.soft), Text(title, style: GlassType.hero), const SizedBox(height: 2), Text(line, style: GlassType.body)],
              ),
            ),
            if (turn)
              const DecoratedBox(
                decoration: BoxDecoration(shape: BoxShape.circle, color: Color(0x1FEDF7F0)),
                child: Padding(padding: EdgeInsets.all(11), child: Icon(Icons.threesixty_rounded, color: EvenlyColors.text, size: 24)),
              ),
          ],
        ),
      ),
      StatueStage(image, height: MediaQuery.sizeOf(context).width * 1320 / 1236, labels: labels),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [Expanded(child: Text('Bu hafta', style: GlassType.strong(16))), Text('$done / $goal antrenman', style: GlassType.strong(16).copyWith(color: GlassColors.mintText))]),
            const SizedBox(height: 14),
            Text(next, style: GlassType.soft),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: SizedBox(
                height: 10,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    const ColoredBox(color: Color(0x1FEDF7F0)),
                    FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: value,
                      child: const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF4F8468), GlassColors.mint]))),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

/// Antrenman bitti: yapılan her set bir vuruş. Kişi dokunur, taş kırılır.
class StatueReward extends StatelessWidget {
  /// Vuruşlar bitti mi: önce vuruş sayacı, sonra sonuç.
  final bool struck;
  final int hits;
  const StatueReward({super.key, required this.struck, this.hits = 7});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Stack(
      children: [
        Positioned(left: 0, right: 0, top: 104, child: SizedBox(height: size.width * 1.38, child: _wide(struck ? 'sonuc' : (hits == 0 ? 'orta' : 'odul')))),
        Positioned.fill(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 52, 20, 26),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(struck ? 'Göğüs ve kol açıldı' : 'Bugün 12 set, 12 vuruş', style: GlassType.hero.copyWith(fontSize: 30, height: 1.15), textAlign: TextAlign.center),
                const SizedBox(height: 6),
                Text(struck ? 'Üst vücut · 34 dk' : 'Taşı kırmak için dokun.', style: GlassType.body.copyWith(fontSize: 16), textAlign: TextAlign.center),
                const Spacer(),
                if (!struck) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < 12; i++)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3.5),
                          child: DecoratedBox(
                            decoration: BoxDecoration(shape: BoxShape.circle, color: i < hits ? GlassColors.amber : const Color(0x33EDF7F0)),
                            child: const SizedBox.square(dimension: 11),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text('$hits / 12', style: GlassType.strong(18), textAlign: TextAlign.center),
                  const SizedBox(height: 34),
                  Text('Geç', style: GlassType.strong(16).copyWith(color: GlassColors.textSoft), textAlign: TextAlign.center),
                  const SizedBox(height: 10),
                ] else ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: BackdropFilter(
                      filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: const Color(0x99203429), borderRadius: BorderRadius.circular(24), border: Border.all(color: const Color(0x40EDF7F0))),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Bugünün rekoru', style: GlassType.strong(13).copyWith(color: GlassColors.amber)),
                              const SizedBox(height: 2),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Expanded(child: Text('Şınav', style: GlassType.section)),
                                  Text('11', style: GlassType.strong(22).copyWith(color: const Color(0xFFB3C5B9))),
                                  const Padding(padding: EdgeInsets.fromLTRB(8, 0, 8, 4), child: Icon(Icons.arrow_forward_rounded, size: 18, color: GlassColors.textSoft)),
                                  Text('14', style: EvenlyText.display.copyWith(fontSize: 40, height: 1, color: GlassColors.mintText)),
                                  Padding(padding: const EdgeInsets.only(left: 6, bottom: 3), child: Text('tekrar', style: GlassType.strong(15))),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: Text('Bu hafta', style: GlassType.strong(16))),
                      Text('2 / 3 antrenman', style: GlassType.strong(16).copyWith(color: GlassColors.mintText)),
                    ],
                  ),
                  const SizedBox(height: 18),
                  GlassButton('Bitti', onPressed: () {}),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _wide(String image) => ShaderMask(
    blendMode: BlendMode.dstIn,
    shaderCallback:
        (r) => const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x00000000), Color(0xFF000000), Color(0xFF000000), Color(0x00000000)],
          stops: [0, 0.12, 0.86, 1],
        ).createShader(r),
    child: ClipRect(child: Transform.scale(scale: 1.5, alignment: const Alignment(0, -0.42), child: Image.file(File('$statueDir/$image.jpg'), fit: BoxFit.cover))),
  );
}
