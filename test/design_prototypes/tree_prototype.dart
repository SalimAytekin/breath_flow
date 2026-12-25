import 'dart:io';
import 'dart:math' as math;

import 'package:breathe_flow/evenly/glass/evenly_glass.dart';
import 'package:breathe_flow/evenly/theme/evenly_theme.dart';
import 'package:flutter/material.dart';

/// "Ağacın" önerisi: İlerleme'deki haftalık sapların yerine geçecek tek ağaç.
/// Yalnız tasarım denemesidir, uygulamaya girmez. Görseller docs/design/agac.
class TreeProto {
  final String image, overline, title, line;

  /// Dal adı, sayısı, dalın yeri (0–1), etiketin yeri (0–1), cılız mı.
  final List<(String, String, Offset, Offset, bool)> branches;

  /// Taze yaprakların yeri.
  final List<Offset> fresh;
  final int done, goal;
  final String? next;
  final double nextValue;

  /// Geri sarma: 0 başlangıç, 1 bugün.
  final double at;
  final String week, weekFacts;
  final List<int> weeks;
  const TreeProto({
    required this.image,
    required this.overline,
    required this.title,
    required this.line,
    this.branches = const [],
    this.fresh = const [],
    this.done = 0,
    this.goal = 3,
    this.next,
    this.nextValue = 0,
    this.at = 1,
    this.week = '',
    this.weekFacts = '',
    this.weeks = const [],
  });
}

class TreeSection extends StatelessWidget {
  final TreeProto p;
  final double top;
  final Widget? header;
  const TreeSection(this.p, {super.key, this.top = 18, this.header});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width, h = w * 1320 / 1236;
    Offset at(Offset f) => Offset(f.dx * w, f.dy * h);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(20, top, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (header != null) header!,
              Text(p.overline, style: GlassType.soft),
              Text(p.title, style: GlassType.hero),
              const SizedBox(height: 2),
              Text(p.line, style: GlassType.body),
            ],
          ),
        ),
        SizedBox(
          height: h,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback: (r) => const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x00000000), Color(0xFF000000), Color(0xFF000000), Color(0x00000000)],
                    stops: [0, 0.16, 0.86, 1],
                  ).createShader(r),
                  child: Image.file(File(p.image), fit: BoxFit.cover),
                ),
              ),
              Positioned.fill(child: CustomPaint(painter: _Lights([for (final f in p.fresh) at(f)], [for (final b in p.branches) (at(b.$3), at(b.$4), b.$5)]))),
              for (final b in p.branches)
                Positioned(
                  left: at(b.$4).dx,
                  top: at(b.$4).dy,
                  child: FractionalTranslation(translation: const Offset(-0.5, -0.5), child: _Pill(b.$1, b.$2, weak: b.$5)),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (p.weeks.isNotEmpty) ...[_Rewind(p), const SizedBox(height: 18)],
              if (p.next != null) ...[
                Row(
                  children: [
                    Expanded(child: Text('Bu hafta', style: GlassType.strong(16))),
                    for (var i = 0; i < p.goal; i++)
                      Padding(padding: const EdgeInsets.only(left: 8), child: CustomPaint(size: const Size(26, 22), painter: _LeafToken(i < p.done))),
                    const SizedBox(width: 10),
                    Text('${p.done} / ${p.goal}', style: GlassType.strong(16)),
                  ],
                ),
                const SizedBox(height: 16),
                Text(p.next!, style: GlassType.soft),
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
                          widthFactor: p.nextValue,
                          child: const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF4F8468), GlassColors.mint]))),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  final String name, value;
  final bool weak;
  const _Pill(this.name, this.value, {this.weak = false});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: const Color(0xCC14251C),
      borderRadius: BorderRadius.circular(13),
      border: Border.all(color: weak ? GlassColors.amber : const Color(0x55CDF3DA), width: weak ? 1.4 : 1),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(name, style: GlassType.strong(13)),
          Text(value, style: GlassType.soft.copyWith(fontSize: 12, height: 1.25, color: weak ? GlassColors.amber : null)),
        ],
      ),
    ),
  );
}

/// Taze yaprakların ışığı, nefesin ateş böcekleri ve etiket çizgileri.
class _Lights extends CustomPainter {
  final List<Offset> fresh;
  final List<(Offset, Offset, bool)> lines;
  const _Lights(this.fresh, this.lines);

  @override
  void paint(Canvas canvas, Size size) {
    void glow(Offset c, double r, Color a, {double core = 0}) {
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = RadialGradient(colors: [a, a.withValues(alpha: a.a * 0.3), a.withValues(alpha: 0)], stops: const [0, 0.4, 1]).createShader(Rect.fromCircle(center: c, radius: r)),
      );
      if (core > 0) canvas.drawCircle(c, core, Paint()..color = const Color(0xFFFFF6D8));
    }

    for (final f in fresh) {
      glow(f, 40, const Color(0x59D9F2A0));
    }
    if (lines.isEmpty) {
      final r = math.Random(21);
      for (var i = 0; i < 11; i++) {
        final p = Offset(size.width * (0.10 + 0.80 * r.nextDouble()), size.height * (0.42 + 0.40 * r.nextDouble()));
        final s = 0.6 + r.nextDouble() * 0.7;
        glow(p, 11 * s, const Color(0x99F0B56A), core: 1.5 * s);
      }
    }
    for (final (a, b, weak) in lines) {
      final c = weak ? GlassColors.amber : const Color(0xCCCDF3DA);
      canvas.drawLine(a, b, Paint()..color = c.withValues(alpha: 0.75)..strokeWidth = 1.2);
      canvas.drawCircle(a, 3.4, Paint()..color = c);
    }
  }

  @override
  bool shouldRepaint(_Lights old) => false;
}

class _LeafToken extends CustomPainter {
  final bool on;
  const _LeafToken(this.on);

  @override
  void paint(Canvas canvas, Size s) {
    final path = Path()
      ..moveTo(s.width * 0.06, s.height * 0.92)
      ..cubicTo(s.width * 0.02, s.height * 0.25, s.width * 0.45, 0, s.width * 0.97, s.height * 0.06)
      ..cubicTo(s.width * 0.98, s.height * 0.70, s.width * 0.55, s.height * 1.02, s.width * 0.06, s.height * 0.92)
      ..close();
    canvas.drawPath(
      path,
      on
          ? (Paint()..shader = const LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: [Color(0xFFDDF3B0), Color(0xFF6FB386)]).createShader(Offset.zero & s))
          : (Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = const Color(0x88CDF3DA)),
    );
  }

  @override
  bool shouldRepaint(_LeafToken old) => false;
}

/// Geri sarma: her çubuk bir hafta; ağaç o haftadaki hâline döner.
class _Rewind extends StatelessWidget {
  final TreeProto p;
  const _Rewind(this.p);

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [Expanded(child: Text(p.week, style: GlassType.strong(17))), Text(p.weekFacts, style: GlassType.body)],
      ),
      const SizedBox(height: 10),
      SizedBox(height: 52, child: CustomPaint(painter: _WeeksPainter(p.weeks, p.at, p.goal))),
      const SizedBox(height: 4),
      Row(children: [Expanded(child: Text('İlk gün', style: GlassType.soft)), Text('Bugün', style: GlassType.soft)]),
    ],
  );
}

class _WeeksPainter extends CustomPainter {
  final List<int> weeks;
  final double at;
  final int goal;
  const _WeeksPainter(this.weeks, this.at, this.goal);

  @override
  void paint(Canvas canvas, Size s) {
    final step = s.width / weeks.length, sel = ((weeks.length - 1) * at).round();
    for (final (i, n) in weeks.indexed) {
      final x = step * (i + 0.5), h = n == 0 ? 4.0 : 10.0 + 7.5 * n, past = i <= sel;
      canvas.drawLine(
        Offset(x, s.height - 6),
        Offset(x, s.height - 6 - h),
        Paint()
          ..strokeCap = StrokeCap.round
          ..strokeWidth = math.min(6, step * 0.5)
          ..color = (n >= goal ? GlassColors.mint : const Color(0xFF6BA584)).withValues(alpha: past ? 1 : 0.28),
      );
    }
    final x = step * (sel + 0.5);
    canvas.drawLine(Offset(x, 0), Offset(x, s.height), Paint()..color = EvenlyColors.text..strokeWidth = 2);
    canvas.drawCircle(Offset(x, s.height - 2), 7, Paint()..color = EvenlyColors.text);
  }

  @override
  bool shouldRepaint(_WeeksPainter old) => false;
}
