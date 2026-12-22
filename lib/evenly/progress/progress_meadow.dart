import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';

import '../../features/body/application/body_state.dart';
import '../../features/body/ui/body_labels.dart' show minutesLabel;
import '../glass/evenly_glass.dart';
import '../widgets/evenly_widgets.dart' show evReduceMotion;

/// Bir haftanın çayırdaki karşılığı. Sayılar [BodyProgress]'in kendi haftalık
/// hesabından gelir; burada yeni bir kural yok.
class MeadowWeek {
  final DateTime start;
  final int sessions;
  final int minutes;
  final int breaths;

  /// Henüz gelmemiş hafta (çayırın sağındaki boş yer).
  final bool ahead;
  const MeadowWeek(this.start, {this.sessions = 0, this.minutes = 0, this.breaths = 0, this.ahead = false});

  /// En az [slots] hafta: geçmiş kısaysa kalan yer gelecek haftalara bırakılır.
  /// Uzun geçmişte son [longest] hafta (yarım yıl) görünür.
  static const slots = 8, longest = 26;

  static List<MeadowWeek> of(BodyProgress p, DateTime now) {
    final current = BodyProgress.weekStart(now);
    DateTime week(int offset) => DateTime(current.year, current.month, current.day + 7 * offset);
    var past = 0;
    if (p.history.isNotEmpty) {
      final oldest = p.history.map((r) => r.at).reduce((a, b) => a.isBefore(b) ? a : b);
      past = (current.difference(BodyProgress.weekStart(oldest)).inHours / (7 * 24)).round();
      past = past.clamp(0, longest - 1);
    }
    return [
      for (var i = -past; i <= math.max(0, slots - 1 - past); i++)
        if (i > 0)
          MeadowWeek(week(i), ahead: true)
        else
          () {
            final body = p.inWeek(week(i));
            return MeadowWeek(
              week(i),
              sessions: body.length,
              minutes: (body.fold<int>(0, (s, r) => s + r.seconds) / 60).round(),
              breaths: p.mindInWeek(week(i)).length,
            );
          }(),
    ];
  }
}

/// Haftaların çayırı: her hafta bir sap, her antrenman sapta bir yaprak çifti.
/// Haftalık hedefe ulaşan sapın ucunda bir ışık yanar. Nefes seansları toprağın
/// altında küçük halkalardır; hedefe sayılmadıkları için sapı uzatmazlar.
///
/// Dokununca ya da yatay kaydırınca o haftanın sayıları altta okunur.
class ProgressMeadow extends StatefulWidget {
  final List<MeadowWeek> weeks;
  final int goal;
  const ProgressMeadow({super.key, required this.weeks, required this.goal});

  static const height = 206.0;

  @override
  State<ProgressMeadow> createState() => _ProgressMeadowState();
}

class _ProgressMeadowState extends State<ProgressMeadow> {
  /// Seçili haftanın bu haftaya uzaklığı (0 = bu hafta).
  int _back = 0;

  int get _now => widget.weeks.lastIndexWhere((w) => !w.ahead);
  int get _index => (_now - _back).clamp(0, _now);

  void _select(int i) {
    final back = _now - i.clamp(0, _now);
    if (back == _back) return;
    GlassHaptics.selection();
    setState(() => _back = back);
  }

  String _range(BuildContext context, MeadowWeek w) {
    final locale = context.locale.toString();
    final end = DateTime(w.start.year, w.start.month, w.start.day + 6);
    final f = DateFormat('d MMM', locale);
    return w.start.month == end.month ? '${w.start.day} – ${f.format(end)}' : '${f.format(w.start)} – ${f.format(end)}';
  }

  List<String> _facts(MeadowWeek w) => [
    // Henüz hiç antrenman yokken sıfır yazılmaz.
    if (widget.weeks.any((x) => x.sessions > 0)) '${w.sessions} ${'ev.progress.sessions'.tr()}',
    if (w.minutes > 0) minutesLabel(w.minutes),
    if (w.breaths > 0) '${w.breaths} ${'ev.progress.breathSessions'.tr()}',
  ];

  @override
  Widget build(BuildContext context) {
    final weeks = widget.weeks, i = _index, w = weeks[i];
    final goalText = 'ev.progress.weeklyGoal'.tr(args: ['${widget.goal}']);
    final met = widget.goal > 0 && w.sessions >= widget.goal;
    String say(int k) => [_range(context, weeks[k]), ..._facts(weeks[k])].join(', ');
    final scaler = MediaQuery.textScalerOf(context);
    final labelStyle = GlassType.soft.copyWith(fontSize: 12);
    final labelH = scaler.scale(12) * 1.35;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          container: true,
          label: goalText,
          value: met ? '${say(i)}, ${'ev.today.goalMet'.tr()}' : say(i),
          increasedValue: i < _now ? say(i + 1) : null,
          decreasedValue: i > 0 ? say(i - 1) : null,
          onIncrease: i < _now ? () => _select(i + 1) : null,
          onDecrease: i > 0 ? () => _select(i - 1) : null,
          excludeSemantics: true,
          child: LayoutBuilder(
            builder: (context, c) {
              final g = MeadowLayout(Size(c.maxWidth, ProgressMeadow.height + labelH), weeks, widget.goal, labelH);
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (d) => _select(g.at(d.localPosition.dx)),
                onHorizontalDragUpdate: (d) => _select(g.at(d.localPosition.dx)),
                child: SizedBox(
                  height: g.size.height,
                  child: RepaintBoundary(
                    child: GlassReveal(
                      value: 1,
                      from: 0,
                      duration: const Duration(milliseconds: 1500),
                      curve: Curves.linear,
                      builder:
                          (_, t) => CustomPaint(
                            painter: _MeadowPainter(
                              g,
                              evReduceMotion(context) ? 1 : t,
                              i,
                              [for (final m in weeks) DateFormat('MMM', context.locale.toString()).format(m.start)],
                              labelStyle,
                              scaler,
                            ),
                          ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        if (_facts(w).isNotEmpty) ...[
          const SizedBox(height: 10),
          ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: GlassSpace.page),
              child: Text.rich(
                TextSpan(
                  children: [TextSpan(text: _range(context, w), style: GlassType.strong(13)), TextSpan(text: '  ·  ${_facts(w).join('  ·  ')}')],
                ),
                style: GlassType.soft,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Çayırın ölçüleri: hafta başına sütun, antrenman başına boy. Boy her haftada
/// aynı ölçekle çizilir, böylece saplar birbiriyle ve hedefle karşılaştırılır.
class MeadowLayout {
  final Size size;
  final List<MeadowWeek> weeks;
  final int goal;
  final double monthHeight;
  MeadowLayout(this.size, this.weeks, this.goal, this.monthHeight);

  static const _top = 26.0, _roots = 26.0, _side = GlassSpace.page - 4;

  double get column => (size.width - _side * 2) / weeks.length;
  double x(int i) => _side + column * (i + 0.5);
  int at(double dx) => ((dx - _side) / column).floor().clamp(0, weeks.length - 1);

  /// Toprak çizgisi hafifçe kabarır; saplar ve hedef çizgisi aynı eğriyi izlemez,
  /// yükseklik [ground] düzleminden ölçülür.
  double get ground => size.height - monthHeight - _roots;
  double get unit {
    final most = weeks.fold(math.max(goal, 1), (m, w) => math.max(m, w.sessions));
    return (ground - _top) / math.max(most, 3);
  }

  /// Hiç antrenman yok: çayır ne büyüyeceğini silik saplarla gösterir.
  bool get empty => weeks.every((w) => w.sessions == 0);

  double get goalY => ground - unit * goal;
}

class _MeadowPainter extends CustomPainter {
  final MeadowLayout g;
  final double t;
  final int selected;
  final List<String> months;
  final TextStyle label;
  final TextScaler scaler;
  const _MeadowPainter(this.g, this.t, this.selected, this.months, this.label, this.scaler);

  static const _light = Color(0xFFF3F6CF), _halo = Color(0xFFC9DF8E);

  @override
  void paint(Canvas canvas, Size size) {
    final n = g.weeks.length, ground = g.ground;
    // Ufuktaki ışık: çayırın arkasında alçak, geniş bir aydınlık.
    final glow = Rect.fromCenter(center: Offset(size.width * 0.5, ground), width: size.width * 1.5, height: 300);
    canvas.save();
    canvas.clipRect(Rect.fromLTRB(0, 0, size.width, ground));
    canvas.drawOval(
      glow,
      Paint()
        ..shader = const RadialGradient(colors: [Color(0x6B8DBE93), Color(0x2E6B9C7C), Color(0x006B9C7C)], stops: [0, 0.5, 1]).createShader(glow),
    );
    canvas.restore();

    _grass(canvas, size);

    // Seçili haftanın arkasında ince bir ışık sütunu (seçilecek tek hafta varsa gerekmez).
    if (g.weeks.where((w) => !w.ahead).length > 1) {
      final sel = Rect.fromCenter(
        center: Offset(g.x(selected), (ground + 10) / 2),
        width: math.max(14, math.min(g.column * 0.8, 32)),
        height: ground + 14,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(sel, const Radius.circular(20)),
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x00EDF7F0), Color(0x1FEDF7F0)],
          ).createShader(sel),
      );
    }

    if (g.goal > 0) {
      final line =
          Paint()
            ..color = GlassColors.textSoft.withValues(alpha: 0.55)
            ..strokeWidth = 1.2
            ..strokeCap = StrokeCap.round;
      for (var x = GlassSpace.page; x < size.width - GlassSpace.page; x += 8) {
        canvas.drawLine(Offset(x, g.goalY), Offset(x + 3, g.goalY), line);
      }
    }

    canvas.drawLine(
      Offset(0, ground),
      Offset(size.width, ground),
      Paint()
        ..strokeWidth = 1
        ..shader = const LinearGradient(
          colors: [Color(0x00CFE8D8), Color(0x66CFE8D8), Color(0x66CFE8D8), Color(0x00CFE8D8)],
          stops: [0, 0.12, 0.88, 1],
        ).createShader(Offset(0, ground) & Size(size.width, 1)),
    );

    for (var i = 0; i < n; i++) {
      // Saplar soldan sağa sırayla büyür.
      final from = n == 1 ? 0.0 : 0.5 * i / (n - 1);
      final k = Curves.easeOutCubic.transform(((t - from) / 0.5).clamp(0.0, 1.0));
      _week(canvas, i, k);
    }
    _months(canvas);
  }

  /// Arka plandaki kısa çimen: yalnız doku, veri değil; bu yüzden çok sönük.
  void _grass(Canvas canvas, Size size) {
    final r = math.Random(7);
    final back =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 1.6;
    for (var x = 0.0; x < size.width; x += 11 + r.nextDouble() * 12) {
      final h = 18 + r.nextDouble() * 26, lean = (r.nextDouble() - 0.5) * 22;
      back.color = GlassColors.glow.withValues(alpha: 0.12 + r.nextDouble() * 0.12);
      canvas.drawPath(
        Path()
          ..moveTo(x, g.ground)
          ..quadraticBezierTo(x + lean * 0.1, g.ground - h * 0.6, x + lean, g.ground - h),
        back,
      );
    }
    final p =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round;
    for (var x = 2.0; x < size.width; x += 4.2 + r.nextDouble() * 3.4) {
      final h = 5 + r.nextDouble() * 11, lean = (r.nextDouble() - 0.5) * 9;
      p
        ..strokeWidth = 0.9 + r.nextDouble() * 0.7
        ..color = GlassColors.glow.withValues(alpha: 0.28 + r.nextDouble() * 0.22);
      canvas.drawPath(
        Path()
          ..moveTo(x, g.ground)
          ..quadraticBezierTo(x + lean * 0.2, g.ground - h * 0.6, x + lean, g.ground - h),
        p,
      );
    }
  }

  void _week(Canvas canvas, int i, double k) {
    final w = g.weeks[i];
    final x = g.x(i), ground = g.ground;
    final wide = math.min(g.column, 46.0);
    final on = i == selected;
    if (w.ahead || w.sessions == 0) {
      // Boş hafta bir eksik değil, bekleyen bir tohum.
      canvas.drawCircle(
        Offset(x, ground),
        w.ahead ? 2 : 2.6,
        Paint()..color = w.ahead ? const Color(0xFF6F8C7B) : (on ? GlassColors.mintText : const Color(0xFF8DAA99)),
      );
    }
    _roots(canvas, x, w.breaths, wide, k);
    if (k <= 0) return;
    if (w.sessions > 0) {
      _plant(canvas, i, w.sessions, k, on: on);
    } else if (g.empty && g.goal > 0) {
      // Silik saplar soldan sağa solar: gelecek uzaklaştıkça belirsizleşir.
      _plant(canvas, i, g.goal, k, ghost: 0.34 * (1 - i / g.weeks.length) + 0.06);
    }
  }

  /// [sessions] antrenmanlık sap. [ghost] verilirse yalnız silik bir örnek.
  void _plant(Canvas canvas, int i, int sessions, double k, {bool on = false, double? ghost}) {
    final x = g.x(i), ground = g.ground;
    final wide = math.min(g.column, 46.0);
    final fade = ghost ?? 1;
    final met = ghost == null && g.goal > 0 && sessions >= g.goal;
    final full = g.unit * sessions, h = full * k;
    // Sap hafifçe eğilir; yön haftaya bağlı, her çizimde aynı.
    final lean = (i.isEven ? 1 : -1) * math.min(wide * 0.12, 5.0);
    Offset at(double y) => Offset(x + lean * math.pow(y / full, 2) * math.sin(y / full * math.pi * 0.9 + 0.4), ground - y);
    final stem = Path()..moveTo(x, ground);
    for (var y = 3.0; y < h; y += 3) {
      final p = at(y);
      stem.lineTo(p.dx, p.dy);
    }
    final tip = at(h);
    stem.lineTo(tip.dx, tip.dy);
    final box = Rect.fromLTRB(x - 1, ground - full, x + 1, ground);
    canvas.drawPath(
      stem,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = wide > 24 ? 2.4 : 1.8
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            (on ? const Color(0xFFCDF3DA) : GlassColors.mint).withValues(alpha: fade),
            (ghost == null ? const Color(0xFF3F7257) : GlassColors.mint).withValues(alpha: fade),
          ],
        ).createShader(box),
    );
    final leaf = math.min(wide * 0.40, 15.0);
    for (var s = 1; s <= sessions; s++) {
      final y = g.unit * (s - 0.42);
      if (y > h) break;
      final grow = ((h - y) / (g.unit * 0.6)).clamp(0.0, 1.0);
      final shade = Color.lerp(const Color(0xFF6BA584), on ? const Color(0xFFCDF3DA) : GlassColors.mint, y / full)!.withValues(alpha: fade);
      _leaf(canvas, at(y), leaf * grow, -1, shade);
      _leaf(canvas, at(math.max(0, y - g.unit * 0.12)), leaf * 0.88 * grow, 1, shade);
    }
    if (met) {
      final f = ((k - 0.8) / 0.2).clamp(0.0, 1.0);
      final halo = math.min(wide * 0.62, 17.0) * (on ? 1.15 : 1) * f;
      if (halo > 0) {
        final c = Rect.fromCircle(center: tip, radius: halo);
        canvas.drawCircle(
          tip,
          halo,
          Paint()
            ..shader = RadialGradient(
              colors: [_halo.withValues(alpha: 0.75), _halo.withValues(alpha: 0.22), _halo.withValues(alpha: 0)],
              stops: const [0, 0.45, 1],
            ).createShader(c),
        );
        canvas.drawCircle(tip, math.max(2.4, math.min(wide * 0.12, 4.2)) * f, Paint()..color = _light);
      }
    }
  }

  void _leaf(Canvas canvas, Offset at, double len, int side, Color color) {
    if (len < 0.5) return;
    final end = at + Offset(side * len, -len * 0.62);
    canvas.drawPath(
      Path()
        ..moveTo(at.dx, at.dy)
        ..quadraticBezierTo(at.dx + side * len * 0.28, at.dy - len * 0.78, end.dx, end.dy)
        ..quadraticBezierTo(at.dx + side * len * 0.86, at.dy + len * 0.10, at.dx, at.dy)
        ..close(),
      Paint()..color = color,
    );
  }

  /// Nefes: toprağın altında alt alta küçük amber halkalar (en çok üçü çizilir,
  /// kesin sayı seçili haftanın satırında yazar).
  void _roots(Canvas canvas, double x, int breaths, double wide, double k) {
    final r = math.min(2.3, wide * 0.16);
    for (var b = 0; b < math.min(breaths, 3); b++) {
      canvas.drawCircle(
        Offset(x, g.ground + 8 + b * 6.6),
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = GlassColors.amber.withValues(alpha: 0.95 * k),
      );
    }
  }

  void _months(Canvas canvas) {
    var free = -1.0;
    for (var i = 0; i < months.length; i++) {
      if (i > 0 && g.weeks[i].start.month == g.weeks[i - 1].start.month) continue;
      final p = TextPainter(text: TextSpan(text: months[i], style: label), textDirection: TextDirection.ltr, textScaler: scaler, maxLines: 1)
        ..layout();
      final x = math.max(GlassSpace.page, g.x(i) - p.width / 2);
      // İlk ay bir haftalıksa yerini sonraki aya bırakır.
      final next = i == 0 && g.weeks.length > 1 && g.weeks[1].start.month != g.weeks[0].start.month && g.column < p.width + 8;
      if (x >= free && !next && x + p.width <= g.size.width) {
        p.paint(canvas, Offset(x, g.size.height - p.height));
        free = x + p.width + 10;
      }
      p.dispose();
    }
  }

  @override
  bool shouldRepaint(_MeadowPainter old) =>
      old.t != t ||
      old.selected != selected ||
      old.g.size != g.size ||
      old.g.goal != g.goal ||
      !identical(old.g.weeks, g.weeks) ||
      old.scaler != scaler;
}

/// Çizginin ve ışığın anlamı. Yaprak ile halkanın anlamı toplamlarda yazar.
class MeadowLegend extends StatelessWidget {
  final int goal;

  /// Işığın anlamı: antrenman yapılana kadar gösterilmez.
  final bool light;
  const MeadowLegend({super.key, required this.goal, this.light = true});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Wrap(
      spacing: 18,
      runSpacing: 6,
      children: [
        _entry(MeadowMark.goal, 'ev.progress.weeklyGoal'.tr(args: ['$goal'])),
        if (light) _entry(MeadowMark.light, 'ev.today.goalMet'.tr()),
      ],
    ),
  );

  static Widget _entry(MeadowMark m, String text) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [MeadowMarkIcon(m), const SizedBox(width: 6), Flexible(child: Text(text, style: GlassType.soft.copyWith(fontSize: 12)))],
  );
}

enum MeadowMark { leaf, light, ring, goal }

/// Çayırdaki işaretin küçük hâli.
class MeadowMarkIcon extends StatelessWidget {
  final MeadowMark mark;
  const MeadowMarkIcon(this.mark, {super.key});

  @override
  Widget build(BuildContext context) => CustomPaint(size: const Size(16, 14), painter: _MarkPainter(mark));
}

class _MarkPainter extends CustomPainter {
  final MeadowMark mark;
  const _MarkPainter(this.mark);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    switch (mark) {
      case MeadowMark.leaf:
        final p = Paint()..color = GlassColors.mint;
        for (final s in [-1.0, 1.0]) {
          canvas.drawPath(
            Path()
              ..moveTo(c.dx, c.dy + 4)
              ..quadraticBezierTo(c.dx + s * 2, c.dy - 3, c.dx + s * 7.5, c.dy - 3)
              ..quadraticBezierTo(c.dx + s * 7, c.dy + 4, c.dx, c.dy + 4)
              ..close(),
            p,
          );
        }
      case MeadowMark.light:
        final r = Rect.fromCircle(center: c, radius: 8);
        canvas.drawCircle(
          c,
          8,
          Paint()
            ..shader = RadialGradient(
              colors: [_MeadowPainter._halo.withValues(alpha: 0.8), _MeadowPainter._halo.withValues(alpha: 0)],
            ).createShader(r),
        );
        canvas.drawCircle(c, 3, Paint()..color = _MeadowPainter._light);
      case MeadowMark.goal:
        final p =
            Paint()
              ..color = GlassColors.textSoft.withValues(alpha: 0.75)
              ..strokeWidth = 1.4
              ..strokeCap = StrokeCap.round;
        for (var x = 1.0; x < size.width; x += 6) {
          canvas.drawLine(Offset(x, c.dy), Offset(x + 2.6, c.dy), p);
        }
      case MeadowMark.ring:
        canvas.drawCircle(
          c,
          3.4,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.6
            ..color = GlassColors.amber,
        );
    }
  }

  @override
  bool shouldRepaint(_MarkPainter old) => old.mark != mark;
}
