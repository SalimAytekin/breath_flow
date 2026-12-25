import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';

import '../../constants/count_text.dart';
import '../../features/body/application/body_state.dart';
import '../../features/body/ui/body_labels.dart' show minutesLabel;
import '../glass/evenly_glass.dart';
import '../widgets/evenly_widgets.dart' show evReduceMotion;
import 'meadow_guide.dart';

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

  /// Varsayılan görünüm son [slots] hafta. Geçmiş daha kısaysa kalan yer gelecek
  /// haftalara bırakılır: kullanıcının başlamadığı haftalar boş geçmiş gibi durmaz.
  static const slots = 8, longest = 26;

  /// İlk kayıttan bu haftaya kadar kaç hafta geçti (bu hafta dahil).
  static int lived(BodyProgress p, DateTime now) {
    if (p.history.isEmpty) return 1;
    final oldest = p.history.map((r) => r.at).reduce((a, b) => a.isBefore(b) ? a : b);
    final days = BodyProgress.weekStart(now).difference(BodyProgress.weekStart(oldest)).inHours / 24;
    return math.max(1, (days / 7).round() + 1);
  }

  /// Sunulan görünümler. Daha uzunu yalnız gösterecek geçmiş varsa çıkar.
  static List<int> spans(BodyProgress p, DateTime now) {
    final n = lived(p, now);
    return [slots, if (n > slots) 12, if (n > 12) longest];
  }

  static List<MeadowWeek> of(BodyProgress p, DateTime now, {int span = slots}) {
    final current = BodyProgress.weekStart(now);
    DateTime week(int offset) => DateTime(current.year, current.month, current.day + 7 * offset);
    final past = math.min(lived(p, now), span) - 1;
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

/// Çayır, zaman aralığı seçimi ve işaretlerin anlamı bir arada.
class MeadowExplorer extends StatefulWidget {
  final BodyProgress progress;
  final int goal;
  final DateTime now;
  const MeadowExplorer({super.key, required this.progress, required this.goal, required this.now});

  @override
  State<MeadowExplorer> createState() => _MeadowExplorerState();
}

class _MeadowExplorerState extends State<MeadowExplorer> {
  int _span = MeadowWeek.slots;

  @override
  Widget build(BuildContext context) {
    final spans = MeadowWeek.spans(widget.progress, widget.now);
    final span = spans.contains(_span) ? _span : spans.first;
    final guide = MeadowGuide.of(context);
    final marks = guide.open ? const Padding(padding: EdgeInsets.only(top: 6), child: MeadowLegend.marks()) : const SizedBox(width: double.infinity);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (spans.length > 1)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: GlassChoiceRail<int>(
              items: [
                for (final n in spans) (n, 'ev.progress.spanWeeks'.tr(args: ['$n']), null),
              ],
              selected: span,
              onChanged: (n) => setState(() => _span = n),
            ),
          ),
        // Aralık değişince çayır yeni saplarla yeniden büyür, bu haftayı seçer.
        ProgressMeadow(
          key: ValueKey(span),
          weeks: MeadowWeek.of(widget.progress, widget.now, span: span),
          goal: widget.goal,
          onExplore: guide.explored,
          info: const MeadowGuideButton(),
        ),
        // Hedef her zaman yazar; işaretlerin anlamı bilgi simgesiyle açılır.
        Padding(
          padding: const EdgeInsets.fromLTRB(GlassSpace.page, 10, GlassSpace.page, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcludeSemantics(child: MeadowLegend.goalLine(widget.goal)),
              // Açılıştaki karar anında uygulanır (1 ms); yalnız kullanıcının dokunuşu hareketlidir.
              if (evReduceMotion(context))
                marks
              else
                AnimatedSize(
                  duration: Duration(milliseconds: guide.animate ? 260 : 1),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.topLeft,
                  child: marks,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Haftaların çayırı: her hafta bir sap, her antrenman sapta bir yaprak çifti.
/// Haftalık hedefe ulaşan sapın ucunda bir ışık yanar. Nefes seansları toprağın
/// altında küçük halkalardır; hedefe sayılmadıkları için sapı uzatmazlar.
///
/// Dokununca ya da parmak yatay sürüklenince o haftanın sayıları altta okunur.
/// Yeni antrenman kaydedilince bu haftanın sapı kaldığı yerden bir boy uzar.
class ProgressMeadow extends StatefulWidget {
  final List<MeadowWeek> weeks;
  final int goal;

  /// Bir haftaya dokunulduğunda ya da çayır sürüklendiğinde.
  final VoidCallback? onExplore;

  /// Seçili haftanın tarih satırının sağ ucu.
  final Widget? info;
  const ProgressMeadow({super.key, required this.weeks, required this.goal, this.onExplore, this.info});

  static const height = 208.0;

  @override
  State<ProgressMeadow> createState() => _ProgressMeadowState();
}

class _ProgressMeadowState extends State<ProgressMeadow> {
  /// Seçili haftanın bu haftaya uzaklığı (0 = bu hafta).
  int _back = 0;
  bool _dragging = false;

  int get _now => widget.weeks.lastIndexWhere((w) => !w.ahead);
  int get _index => (_now - _back).clamp(0, _now);

  void _select(int i) {
    widget.onExplore?.call();
    final back = _now - i.clamp(0, _now);
    if (back == _back) return;
    GlassHaptics.selection();
    setState(() => _back = back);
  }

  @override
  void didUpdateWidget(ProgressMeadow old) {
    super.didUpdateWidget(old);
    int current(List<MeadowWeek> w) => w.lastWhere((x) => !x.ahead).sessions;
    // Yeni kayıt: büyüyen sap görülsün diye seçim bu haftaya döner.
    if (current(widget.weeks) > current(old.weeks)) _back = 0;
  }

  void _drag(bool on) {
    if (_dragging != on) setState(() => _dragging = on);
  }

  String _range(BuildContext context, MeadowWeek w) {
    final locale = context.locale.toString();
    final end = DateTime(w.start.year, w.start.month, w.start.day + 6);
    final f = DateFormat.MMMd(locale), from = f.format(w.start), to = f.format(end);
    if (w.start.month != end.month) return '$from – $to';
    // Ay bir kez yazılır; başta mı sonda mı olduğu dile bağlı ("Dec 21 – 27", "21. – 27. Dez").
    if (!RegExp(r'^\d').hasMatch(from)) return '$from – ${end.day}';
    return '${RegExp(r'^\d+\.?').stringMatch(from)} – $to';
  }

  List<(MeadowMark, String)> _facts(MeadowWeek w) => [
    (MeadowMark.leaf, ['${w.sessions} ${countText('ev.progress.sessions', w.sessions)}', if (w.minutes > 0) minutesLabel(w.minutes)].join(' · ')),
    if (w.breaths > 0) (MeadowMark.ring, '${w.breaths} ${countText('ev.progress.breathSessions', w.breaths)}'),
  ];

  @override
  Widget build(BuildContext context) {
    final weeks = widget.weeks, i = _index, w = weeks[i];
    final goalText = countText('ev.progress.weeklyGoal', widget.goal);
    final met = widget.goal > 0 && w.sessions >= widget.goal;
    String say(int k) => [_range(context, weeks[k]), for (final (_, f) in _facts(weeks[k])) f].join(', ');
    final scaler = MediaQuery.textScalerOf(context);
    final labelStyle = GlassType.soft.copyWith(fontSize: 12);
    final labelH = scaler.scale(12) * 1.4;
    final locale = context.locale.toString();
    final months = [for (final m in weeks) DateFormat('MMM', locale).format(m.start)];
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
              final g = MeadowLayout(Size(c.maxWidth, ProgressMeadow.height + labelH * 2), weeks, widget.goal, labelH, dayWidth: scaler.scale(17));
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (d) => _select(g.at(d.localPosition.dx)),
                onHorizontalDragStart: (d) {
                  _drag(true);
                  _select(g.at(d.localPosition.dx));
                },
                onHorizontalDragUpdate: (d) => _select(g.at(d.localPosition.dx)),
                onHorizontalDragEnd: (_) => _drag(false),
                onHorizontalDragCancel: () => _drag(false),
                child: SizedBox(
                  height: g.size.height,
                  child: RepaintBoundary(
                    child: GlassReveal(
                      value: 1,
                      from: 0,
                      duration: const Duration(milliseconds: 1500),
                      curve: Curves.linear,
                      // Bu haftanın sapı: yeni antrenmanda eski boyundan yenisine uzar.
                      builder:
                          (_, t) => GlassReveal(
                            key: ValueKey(weeks[_now].start),
                            value: weeks[_now].sessions.toDouble(),
                            duration: const Duration(milliseconds: 1500),
                            curve: Curves.easeInOutCubic,
                            builder:
                                (context, live) => CustomPaint(
                                  painter: _MeadowPainter(
                                    g.growing(_now, live),
                                    evReduceMotion(context) ? 1 : t,
                                    i,
                                    months,
                                    labelStyle,
                                    scaler,
                                    dim: _dragging || _back != 0,
                                  ),
                                ),
                          ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ExcludeSemantics(
                child: Padding(
                  padding: const EdgeInsets.only(left: GlassSpace.page, top: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 12,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(_range(context, w), style: GlassType.strong(17)),
                          if (met) MeadowLegend.entry(MeadowMark.light, 'ev.today.goalMet'.tr(), GlassType.strong(13)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Wrap(spacing: 18, runSpacing: 2, children: [for (final (m, text) in _facts(w)) MeadowLegend.entry(m, text, GlassType.body)]),
                    ],
                  ),
                ),
              ),
            ),
            // Simgenin kendisi sayfa kenarına hizalanır, dokunma alanı taşar.
            Padding(padding: const EdgeInsets.only(right: GlassSpace.page - 14), child: widget.info),
          ],
        ),
      ],
    );
  }
}

/// Seans sonucundaki çayır: İlerleme'dekiyle aynı çizim ve aynı veri, dokunmasız.
/// Kayıt düşünce bu haftanın sapına bir yaprak çifti eklenir; hedef dolduysa ucundaki
/// ışık yanar. Aynı kayda eklenen devam seansı yeni yaprak açmaz (sayı değişmez).
class MeadowGlimpse extends StatelessWidget {
  final BodyProgress progress;
  final int goal;
  final DateTime now;
  const MeadowGlimpse({super.key, required this.progress, required this.goal, required this.now});

  static const height = 150.0;

  @override
  Widget build(BuildContext context) {
    final weeks = MeadowWeek.of(progress, now);
    final at = weeks.lastIndexWhere((w) => !w.ahead);
    final scaler = MediaQuery.textScalerOf(context);
    final labelH = scaler.scale(12) * 1.4;
    final locale = context.locale.toString();
    final months = [for (final m in weeks) DateFormat('MMM', locale).format(m.start)];
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, c) {
          final g = MeadowLayout(Size(c.maxWidth, height + labelH * 2), weeks, goal, labelH, dayWidth: scaler.scale(17));
          return SizedBox(
            height: g.size.height,
            child: RepaintBoundary(
              child: GlassReveal(
                key: ValueKey(weeks[at].start),
                value: weeks[at].sessions.toDouble(),
                duration: const Duration(milliseconds: 1500),
                curve: Curves.easeInOutCubic,
                builder:
                    (context, live) => CustomPaint(
                      painter: _MeadowPainter(g.growing(at, live), 1, at, months, GlassType.soft.copyWith(fontSize: 12), scaler),
                    ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Çayırın ölçüleri: hafta başına sütun, antrenman başına boy. Boy her haftada
/// aynı ölçekle çizilir, böylece saplar birbiriyle ve hedefle karşılaştırılır.
class MeadowLayout {
  final Size size;
  final List<MeadowWeek> weeks;
  final int goal;
  final double label;

  /// Hafta başının gün sayısı için gereken en ("30").
  final double dayWidth;

  /// Büyümekte olan haftanın sırası ve o anki (kesirli) antrenman sayısı.
  final int? growingAt;
  final double live;
  MeadowLayout(this.size, this.weeks, this.goal, this.label, {this.dayWidth = 17, this.growingAt, this.live = 0});

  MeadowLayout growing(int i, double live) => MeadowLayout(size, weeks, goal, label, dayWidth: dayWidth, growingAt: i, live: live);

  double sessions(int i) => i == growingAt ? live : weeks[i].sessions.toDouble();

  /// Sütunlar yeterince genişse her sapın altında haftanın ilk günü yazar.
  bool get days => column >= dayWidth + 6;

  static const _top = 26.0, _roots = 26.0, _side = GlassSpace.page - 4;

  double get column => (size.width - _side * 2) / weeks.length;
  double x(int i) => _side + column * (i + 0.5);
  int at(double dx) => ((dx - _side) / column).floor().clamp(0, weeks.length - 1);

  /// Toprak çizgisi hafifçe kabarır; saplar ve hedef çizgisi aynı eğriyi izlemez,
  /// yükseklik [ground] düzleminden ölçülür.
  double get ground => size.height - label * (days ? 2 : 1) - _roots;
  double get unit {
    var most = math.max(goal, 1).toDouble();
    for (var i = 0; i < weeks.length; i++) {
      most = math.max(most, sessions(i));
    }
    return (ground - _top) / math.max(most, 3);
  }

  double get goalY => ground - unit * goal;
}

/// Ufuktaki ışık: çayırın arkasında alçak, geniş bir aydınlık.
void _meadowGlow(Canvas canvas, Size size, double ground) {
  final glow = Rect.fromCenter(center: Offset(size.width * 0.5, ground), width: size.width * 1.5, height: 300);
  canvas.save();
  canvas.clipRect(Rect.fromLTRB(0, 0, size.width, ground));
  canvas.drawOval(
    glow,
    Paint()..shader = const RadialGradient(colors: [Color(0x6B8DBE93), Color(0x2E6B9C7C), Color(0x006B9C7C)], stops: [0, 0.5, 1]).createShader(glow),
  );
  canvas.restore();
}

/// Arka plandaki kısa çimen: yalnız doku, veri değil; bu yüzden çok sönük.
void _meadowGrass(Canvas canvas, Size size, double ground) {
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
        ..moveTo(x, ground)
        ..quadraticBezierTo(x + lean * 0.1, ground - h * 0.6, x + lean, ground - h),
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
        ..moveTo(x, ground)
        ..quadraticBezierTo(x + lean * 0.2, ground - h * 0.6, x + lean, ground - h),
      p,
    );
  }
}

void _meadowLeaf(Canvas canvas, Offset at, double len, int side, Color color) {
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

class _MeadowPainter extends CustomPainter {
  final MeadowLayout g;
  final double t;
  final int selected;
  final List<String> months;
  final TextStyle label;
  final TextScaler scaler;

  /// Başka bir hafta incelenirken kalan saplar geri çekilir.
  final bool dim;
  const _MeadowPainter(this.g, this.t, this.selected, this.months, this.label, this.scaler, {this.dim = false});

  static const _light = Color(0xFFF3F6CF), _halo = Color(0xFFC9DF8E);

  @override
  void paint(Canvas canvas, Size size) {
    final n = g.weeks.length, ground = g.ground;
    // Ufuktaki ışık: çayırın arkasında alçak, geniş bir aydınlık.
    _meadowGlow(canvas, size, ground);
    _meadowGrass(canvas, size, ground);

    // Seçili hafta: gökten gün yazısına kadar inen ışık sütunu.
    final sel = Rect.fromLTRB(
      0,
      4,
      math.max(16, math.min(g.column * 0.92, 40)),
      g.days ? ground + MeadowLayout._roots + g.label + 2 : ground + 26,
    ).shift(Offset(g.x(selected), 0));
    final pill = RRect.fromRectAndRadius(sel.shift(Offset(-sel.width / 2, 0)), Radius.circular(math.min(sel.width / 2, 14)));
    canvas.drawRRect(
      pill,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x00EDF7F0), Color(0x1AEDF7F0), Color(0x3DEDF7F0)],
          stops: [0, 0.5, 1],
        ).createShader(sel),
    );
    canvas.drawRRect(
      pill.deflate(0.6),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x00CDF3DA), Color(0x00CDF3DA), Color(0x99CDF3DA)],
          stops: [0, 0.35, 1],
        ).createShader(sel),
    );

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
    _axis(canvas);
  }

  void _week(Canvas canvas, int i, double k) {
    final w = g.weeks[i];
    final sessions = g.sessions(i);
    final x = g.x(i), ground = g.ground;
    final wide = math.min(g.column, 46.0);
    final on = i == selected;
    if (w.ahead || sessions == 0) {
      // Boş hafta bir eksik değil, bekleyen bir tohum.
      canvas.drawCircle(
        Offset(x, ground),
        w.ahead ? 2 : 2.6,
        Paint()..color = w.ahead ? const Color(0xFF6F8C7B) : (on ? GlassColors.mintText : const Color(0xFF8DAA99)),
      );
    }
    _roots(canvas, x, w.breaths, wide, k * (dim && !on ? 0.5 : 1));
    if (k <= 0) return;
    if (sessions > 0) _plant(canvas, i, sessions, k, on: on);
  }

  /// [sessions] antrenmanlık sap; büyürken kesirlidir.
  void _plant(Canvas canvas, int i, double sessions, double k, {bool on = false}) {
    final x = g.x(i), ground = g.ground;
    final wide = math.min(g.column, 46.0);
    final fade = dim && !on ? 0.5 : 1.0;
    // Işık, hedefi tamamlayan yaprak açılırken yanar.
    final met = g.goal > 0 ? ((sessions - g.goal + 0.15) / 0.15).clamp(0.0, 1.0) : 0.0;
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
          colors: [(on ? const Color(0xFFCDF3DA) : GlassColors.mint).withValues(alpha: fade), const Color(0xFF3F7257).withValues(alpha: fade)],
        ).createShader(box),
    );
    final leaf = math.min(wide * 0.40, 15.0);
    for (var s = 1; s <= sessions.ceil(); s++) {
      final y = g.unit * (s - 0.42);
      if (y > h) break;
      final grow = ((h - y) / (g.unit * 0.6)).clamp(0.0, 1.0);
      final shade = Color.lerp(const Color(0xFF6BA584), on ? const Color(0xFFCDF3DA) : GlassColors.mint, y / full)!.withValues(alpha: fade);
      _meadowLeaf(canvas, at(y), leaf * grow, -1, shade);
      _meadowLeaf(canvas, at(math.max(0, y - g.unit * 0.12)), leaf * 0.88 * grow, 1, shade);
    }
    if (met > 0) {
      final f = ((k - 0.8) / 0.2).clamp(0.0, 1.0) * met;
      final halo = math.min(wide * 0.62, 17.0) * (on ? 1.15 : 1) * f;
      if (halo > 0) {
        final c = Rect.fromCircle(center: tip, radius: halo);
        canvas.drawCircle(
          tip,
          halo,
          Paint()
            ..shader = RadialGradient(
              colors: [_halo.withValues(alpha: 0.75 * fade), _halo.withValues(alpha: 0.22 * fade), _halo.withValues(alpha: 0)],
              stops: const [0, 0.45, 1],
            ).createShader(c),
        );
        canvas.drawCircle(tip, math.max(2.4, math.min(wide * 0.12, 4.2)) * f, Paint()..color = _light.withValues(alpha: fade));
      }
    }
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

  /// Altta haftanın ilk günü ve ayı: her sapın bir takvim haftası olduğu okunur.
  void _axis(Canvas canvas) {
    if (g.days) {
      for (final (i, w) in g.weeks.indexed) {
        final style = i == selected ? GlassType.strong(12) : (w.ahead ? label.copyWith(color: GlassColors.textSoft.withValues(alpha: 0.6)) : label);
        final p = TextPainter(text: TextSpan(text: '${w.start.day}', style: style), textDirection: TextDirection.ltr, textScaler: scaler)..layout();
        p.paint(canvas, Offset(g.x(i) - p.width / 2, g.ground + MeadowLayout._roots - 1));
        p.dispose();
      }
    }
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
      old.dim != dim ||
      old.g.live != g.live ||
      old.g.size != g.size ||
      old.g.goal != g.goal ||
      !identical(old.g.weeks, g.weeks) ||
      old.scaler != scaler;
}

/// İşaretlerin anlamı: sap bir hafta, yaprak çifti bir antrenman, halka bir nefes.
class MeadowLegend extends StatelessWidget {
  final int? goal;
  const MeadowLegend({super.key, required int this.goal});

  /// Yalnız işaretlerin anlamı; hedef satırı ayrı yazılır ([goalLine]).
  const MeadowLegend.marks({super.key}) : goal = null;

  static TextStyle get _style => GlassType.soft.copyWith(fontSize: 12);

  static Widget goalLine(int goal) => entry(MeadowMark.goal, countText('ev.progress.weeklyGoal', goal), _style);

  @override
  Widget build(BuildContext context) {
    final n = goal;
    final marks = Wrap(
      spacing: 16,
      runSpacing: 6,
      children: [
        for (final (m, text) in [
          (MeadowMark.stem, 'ev.progress.keyWeek'.tr()),
          (MeadowMark.leaf, 'ev.progress.keyWorkout'.tr()),
          (MeadowMark.ring, 'ev.progress.keyBreath'.tr()),
        ])
          Semantics(container: true, child: entry(m, text, _style)),
        if (n != null) goalLine(n),
      ],
    );
    // Filizin yanında süstür; çayırda bilgi simgesiyle açılan metin okunur.
    return n == null ? marks : ExcludeSemantics(child: marks);
  }

  static Widget entry(MeadowMark m, String text, TextStyle style) =>
      Row(mainAxisSize: MainAxisSize.min, children: [MeadowMarkIcon(m), const SizedBox(width: 6), Flexible(child: Text(text, style: style))]);
}

/// Yeni kullanıcı: toprağı yeni yarmış tek bir filiz. Veri değildir, bu yüzden
/// ekran okuyucuya söylenmez; yalnız nefes yapan kullanıcının seansları kökte
/// amber halkalar olarak durur (sayısı toplamlarda yazar).
class ProgressSprout extends StatelessWidget {
  final int breaths;
  const ProgressSprout({super.key, this.breaths = 0});

  static const height = 262.0;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      height: height,
      child: RepaintBoundary(
        child: GlassReveal(
          value: 1,
          from: 0,
          duration: const Duration(milliseconds: 1900),
          curve: Curves.easeOutCubic,
          builder: (_, t) => CustomPaint(painter: _SproutPainter(t, math.min(breaths, 5))),
        ),
      ),
    ),
  );
}

class _SproutPainter extends CustomPainter {
  final double t;
  final int breaths;
  const _SproutPainter(this.t, this.breaths);

  @override
  void paint(Canvas canvas, Size size) {
    final ground = size.height - 36, x = size.width / 2;
    _meadowGlow(canvas, size, ground);
    // Filizin arkasındaki sabah ışığı.
    final sun = Rect.fromCircle(center: Offset(x, ground - 82), radius: 140);
    canvas.save();
    canvas.clipRect(Rect.fromLTRB(0, 0, size.width, ground));
    canvas.drawCircle(
      sun.center,
      140,
      Paint()
        ..shader = RadialGradient(
          colors: [const Color(0xFFE6F0B8).withValues(alpha: 0.42 * t), const Color(0xFFB9D795).withValues(alpha: 0.14 * t), const Color(0x00B9D795)],
          stops: const [0, 0.45, 1],
        ).createShader(sun),
    );
    canvas.restore();
    _meadowGrass(canvas, size, ground);

    // Küçük toprak tümseği.
    final mound =
        Path()
          ..moveTo(x - 58, ground + 1)
          ..cubicTo(x - 30, ground - 1, x - 22, ground - 11, x, ground - 11)
          ..cubicTo(x + 22, ground - 11, x + 30, ground - 1, x + 58, ground + 1)
          ..close();
    canvas.drawPath(
      mound,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF3B5A47), Color(0xFF1B2E24)],
        ).createShader(Rect.fromLTRB(x - 58, ground - 11, x + 58, ground + 1)),
    );
    canvas.drawLine(
      Offset(0, ground),
      Offset(size.width, ground),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0x00CFE8D8), Color(0x66CFE8D8), Color(0x00CFE8D8)],
        ).createShader(Offset(0, ground) & Size(size.width, 1)),
    );

    // Gövde: önce toprağı yarar, sonra yapraklar açılır.
    final rise = (t / 0.7).clamp(0.0, 1.0), open = ((t - 0.4) / 0.6).clamp(0.0, 1.0);
    final base = Offset(x, ground - 9);
    final tip = base + Offset(6 * rise, -86 * rise);
    final stem =
        Path()
          ..moveTo(base.dx, base.dy)
          ..cubicTo(base.dx - 9 * rise, base.dy - 28 * rise, base.dx - 4 * rise, base.dy - 62 * rise, tip.dx, tip.dy);
    canvas.drawPath(
      stem,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFB4E6C3), Color(0xFF4F8A68)],
        ).createShader(Rect.fromPoints(base, tip).inflate(8)),
    );
    if (open > 0) {
      _cotyledon(canvas, tip, -0.42, 60 * open, -1);
      _cotyledon(canvas, tip, -0.62, 51 * open, 1);
    }

    for (var b = 0; b < breaths; b++) {
      canvas.drawCircle(
        Offset(x + (b - (breaths - 1) / 2) * 15, ground + 15 + (b.isOdd ? 5 : 0)),
        4,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8
          ..color = GlassColors.amber.withValues(alpha: t),
      );
    }
  }

  /// Dolgun ilk yaprak: ucu yuvarlak, ortasında açık bir damar.
  void _cotyledon(Canvas canvas, Offset at, double tilt, double len, int side) {
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.scale(side.toDouble(), 1);
    canvas.rotate(tilt);
    final w = len * 0.34;
    final leaf =
        Path()
          ..moveTo(0, 0)
          ..cubicTo(len * 0.22, -w * 1.25, len * 0.78, -w * 1.3, len, -w * 0.12)
          ..cubicTo(len * 0.86, w * 0.72, len * 0.32, w * 0.75, 0, 0)
          ..close();
    canvas.drawPath(
      leaf,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Color(0xFFD8F6E0), Color(0xFF8ED0A6), Color(0xFF5B9A77)],
          stops: [0, 0.5, 1],
        ).createShader(Rect.fromLTRB(0, -w, len, w)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(len * 0.08, -w * 0.05)
        ..quadraticBezierTo(len * 0.45, -w * 0.32, len * 0.82, -w * 0.18),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..strokeCap = StrokeCap.round
        ..color = const Color(0x80F2FBF4),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SproutPainter old) => old.t != t || old.breaths != breaths;
}

enum MeadowMark { stem, leaf, light, ring, goal }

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
      case MeadowMark.stem:
        canvas.drawLine(
          Offset(c.dx, c.dy + 7),
          Offset(c.dx, c.dy - 7),
          Paint()
            ..color = GlassColors.mint
            ..strokeWidth = 2.4
            ..strokeCap = StrokeCap.round,
        );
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
