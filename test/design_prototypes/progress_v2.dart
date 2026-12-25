import 'dart:math' as math;

import 'package:breathe_flow/evenly/assets/evenly_assets.dart';
import 'package:breathe_flow/evenly/glass/evenly_glass.dart';
import 'package:breathe_flow/evenly/progress/meadow_guide.dart';
import 'package:breathe_flow/evenly/progress/progress_meadow.dart';
import 'package:breathe_flow/evenly/theme/evenly_theme.dart';
import 'package:breathe_flow/evenly/widgets/ev_trend_chart.dart';
import 'package:breathe_flow/evenly/widgets/glass_header.dart';
import 'package:breathe_flow/features/body/application/body_state.dart';
import 'package:breathe_flow/features/body/domain/body_models.dart';
import 'package:breathe_flow/features/body/domain/journey_v2/performance.dart';
import 'package:breathe_flow/features/body/domain/set_tracking.dart';
import 'package:breathe_flow/features/body/ui/body_common.dart' show ExerciseThumb;
import 'package:breathe_flow/features/body/ui/player_picture.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';

import 'progress_v2_data.dart';

/// İlerleme ekranı önerisi (yalnız görsel karar için; uygulamaya bağlı değil).
/// Sıra: güçleniyor muyum, düzenli miyim, bütün vücudum çalışıyor mu, kilom.

const _tint = Color(0xFF7FB496);
Widget _page(Widget child, {double top = 0}) => Padding(padding: EdgeInsets.fromLTRB(GlassSpace.page, top, GlassSpace.page, 0), child: child);
String _day(DateTime d) => DateFormat.MMMd('tr_TR').format(d);

class ProgressV2 extends StatelessWidget {
  final SampleUser user;
  final Map<String, Exercise> exercises;
  const ProgressV2({super.key, required this.user, required this.exercises});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final moves = MoveTrend.of(user.logs, exercises)..sort((a, b) => b.gain.compareTo(a.gain));
    // En çok gelişen: bugünkü programda hâlâ yapılan hareketlerden.
    final current = moves.where((m) => now.difference(m.logs.last.at).inDays < 21).toList();
    final start = user.progress.bodySessions < 4;
    final hero = start ? current.firstWhere((m) => m.exercise.id.endsWith('push_up')) : current.first;
    const shown = ['goblet_squat', 'dumbbell_rdl', 'dumbbell_row', 'plank'];
    final rows = [for (final id in shown) ...current.where((m) => m.exercise.id == id)];
    final p = user.progress;
    return GlassAtmosphere(
      child: MeadowGuide(
        shown: true,
        child: SafeArea(
          top: false,
          bottom: false,
          child: ListView(
            padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top, bottom: 32 + glassBottomInset(context)),
            physics: const ClampingScrollPhysics(),
            children: [
              Stack(
                children: [
                  Padding(padding: const EdgeInsets.only(top: 74), child: HeroGain(move: hero, now: now)),
                  GlassHeader(overline: 'İlerleme', title: 'Gelişimin', onProfile: () {}),
                ],
              ),
              const SizedBox(height: 20),
              _page(
                GlassGroup(
                  dividerInset: 96,
                  children: [
                    for (final m in rows) MoveRow(move: m),
                    _MoreRow('Bütün hareketlerin', '${current.length}'),
                  ],
                ),
              ),
              GlassSection(
                start ? 'İlk haftan' : '${p.weeksStreak(3, now)} hafta üst üste',
                subtitle: start ? 'Hedefin haftada 3 antrenman. Bir tane kaldı.' : 'Toplam ${p.bodySessions} antrenman, ${p.bodyMinutes ~/ 60} saat',
              ),
              const SizedBox(height: 6),
              MeadowExplorer(progress: p, goal: 3, now: now),
              if (!start) ...[
                const GlassSection('Kasların', subtitle: 'Haftalık set, son 4 hafta. Çizgi: sana yeten set.'),
                _page(MuscleGrid(sets: weeklySets(user.logs, exercises, now))),
              ],
              GlassSection('Kilon', action: 'Kilo ekle', onAction: () {}),
              _page(WeightCard(log: user.profile.weightLog, goal: user.profile.targetWeightKg!)),
              GlassSection('Son antrenmanların', action: 'Tümü', onAction: () {}),
              _page(
                GlassGroup(
                  dividerInset: 18,
                  children: [for (final r in p.history.take(3)) SessionRow(record: r, logs: user.logs, moves: moves)],
                ),
              ),
              _page(
                GlassGroup(
                  dividerInset: 18,
                  children: [_MoreRow('Kontrol testlerin', start ? '4. haftada' : '3 testte daha iyi'), _MoreRow('Rozetlerin', start ? '1 / 12' : '9 / 12')],
                ),
                top: GlassSpace.block,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// En çok gelişen hareket: kişi ekranın içinde, altında başladığı ve bugünkü sayı.
class HeroGain extends StatelessWidget {
  final MoveTrend move;
  final DateTime now;
  const HeroGain({super.key, required this.move, required this.now});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final weeks = math.max(1, (now.difference(move.logs.first.at).inDays / 7).round());
    final big = EvenlyText.display.copyWith(fontSize: 76, height: 1, letterSpacing: -3);
    final start = move.logs.length < 2;
    return HeroPicture(
      exercise: move.exercise,
      width: w,
      above: _page(
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(start ? 'Başlangıç noktan' : 'En çok geliştiğin hareket', style: GlassType.soft),
            Text(move.exercise.name.of('tr'), style: GlassType.hero),
          ],
        ),
        top: 14,
      ),
      below: _page(
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (!start) ...[
              Text('${move.first.amount}', style: big.copyWith(fontSize: 44, letterSpacing: -1.5, color: const Color(0xFF9DB3A4))),
              const Padding(
                padding: EdgeInsets.fromLTRB(10, 0, 10, 9),
                child: Icon(Icons.arrow_forward_rounded, size: 24, color: GlassColors.textSoft),
              ),
            ],
            Text('${move.last.amount}', style: big.copyWith(color: GlassColors.mintText)),
            const SizedBox(width: 10),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(start ? 'tekrar, en iyi setin' : 'tekrar', style: GlassType.strong(17)),
                    Text(start ? 'Bir sonraki sefer bunu geç.' : '$weeks haftada', style: GlassType.soft),
                  ],
                ),
              ),
            ),
            if (!start) SizedBox(width: 96, height: 58, child: CustomPaint(painter: SparkPainter([for (final s in move.tops) power(s)], strong: true))),
          ],
        ),
      ),
    );
  }
}

/// Kişi ekranın zemininde durur; başlık ve sayılar onun üstünde çizilir.
class HeroPicture extends StatelessWidget {
  final Exercise exercise;
  final double width;
  final Widget above;
  final Widget below;
  const HeroPicture({super.key, required this.exercise, required this.width, required this.above, required this.below});

  @override
  Widget build(BuildContext context) => CustomMultiChildLayout(
    delegate: _HeroLayout(PlayerPicture.figureHeight(exercise.id, width) + 14),
    children: [
      LayoutId(id: 0, child: PlayerPicture(exercise: exercise, tint: _tint, animate: false)),
      LayoutId(id: 1, child: above),
      LayoutId(id: 2, child: below),
    ],
  );
}

class _HeroLayout extends MultiChildLayoutDelegate {
  final double picture;
  _HeroLayout(this.picture);
  static const top = 58.0, bottom = 88.0;
  @override
  Size getSize(BoxConstraints c) => Size(c.maxWidth, top + picture + bottom);
  @override
  void performLayout(Size size) {
    final wide = BoxConstraints.tightFor(width: size.width);
    layoutChild(0, BoxConstraints.tight(Size(size.width, picture)));
    positionChild(0, const Offset(0, top));
    layoutChild(1, wide);
    positionChild(1, Offset.zero);
    final b = layoutChild(2, wide);
    positionChild(2, Offset(0, size.height - b.height));
  }

  @override
  bool shouldRelayout(_HeroLayout old) => old.picture != picture;
}

class MoveRow extends StatelessWidget {
  final MoveTrend move;
  const MoveRow({super.key, required this.move});

  @override
  Widget build(BuildContext context) => GlassTouch(
    borderRadius: BorderRadius.zero,
    onTap: () {},
    child: Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 16, 10),
      child: Row(
        children: [
          ExerciseThumb(move.exercise, width: 68),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(move.exercise.name.of('tr').replaceFirst('Dumbbell ', ''), style: GlassType.strong(15).copyWith(height: 1.3)),
                const SizedBox(height: 1),
                Text(move.unit(move.last), style: GlassType.soft),
              ],
            ),
          ),
          const SizedBox(width: 10),
          if (move.logs.length > 1) SizedBox(width: 56, height: 30, child: CustomPaint(painter: SparkPainter([for (final s in move.tops) power(s)]))),
          const SizedBox(width: 12),
          SizedBox(
            width: 56,
            child: Text(
              move.logs.length > 1 ? move.change : 'ilk kayıt',
              textAlign: TextAlign.end,
              style: move.logs.length > 1 ? GlassType.strong(15).copyWith(color: GlassColors.mintText) : GlassType.soft,
            ),
          ),
        ],
      ),
    ),
  );
}

class _MoreRow extends StatelessWidget {
  final String title;
  final String value;
  const _MoreRow(this.title, this.value);

  @override
  Widget build(BuildContext context) => GlassTouch(
    borderRadius: BorderRadius.zero,
    onTap: () {},
    child: Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 14, 14),
      child: Row(
        children: [
          Expanded(child: Text(title, style: GlassType.strong(15))),
          Text(value, style: GlassType.soft),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right_rounded, color: GlassColors.textSoft, size: 22),
        ],
      ),
    ),
  );
}

/// Küçük gidiş çizgisi; son nokta parlar.
class SparkPainter extends CustomPainter {
  final List<double> v;
  final bool strong;
  const SparkPainter(this.v, {this.strong = false});

  @override
  void paint(Canvas canvas, Size size) {
    final lo = v.reduce(math.min), hi = v.reduce(math.max);
    final r = strong ? 5.0 : 3.0;
    final area = Rect.fromLTRB(r, r + 2, size.width - r - 2, size.height - r - 2);
    final at = [
      for (final (i, x) in v.indexed)
        Offset(area.left + area.width * i / math.max(1, v.length - 1), hi == lo ? area.center.dy : area.bottom - area.height * (x - lo) / (hi - lo)),
    ];
    final path = Path()..moveTo(at.first.dx, at.first.dy);
    for (final o in at.skip(1)) {
      path.lineTo(o.dx, o.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strong ? 3 : 2
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..shader = LinearGradient(colors: [GlassColors.mint.withValues(alpha: 0.35), GlassColors.mint]).createShader(Offset.zero & size),
    );
    canvas.drawCircle(at.last, r * 2.2, Paint()..color = GlassColors.mint.withValues(alpha: 0.28)..maskFilter = MaskFilter.blur(BlurStyle.normal, r));
    canvas.drawCircle(at.last, r, Paint()..color = const Color(0xFFE6F7EC));
  }

  @override
  bool shouldRepaint(SparkPainter old) => old.v != v;
}

/// Kas gruplarının haftalık seti; dikey çizgi motorun o kişiden en az istediği set.
class MuscleGrid extends StatelessWidget {
  final List<(String, double, double)> sets;
  const MuscleGrid({super.key, required this.sets});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final w = (c.maxWidth - 26) / 2;
      return Wrap(
        spacing: 26,
        runSpacing: 16,
        children: [
          for (final (name, done, need) in sets)
            SizedBox(
              width: w,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(name, style: GlassType.strong(14))),
                      Text('${done.round()}', style: GlassType.strong(16).copyWith(color: done.round() >= need ? GlassColors.mintText : null)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  SizedBox(height: 14, child: CustomPaint(painter: _MusclePainter(done, need))),
                ],
              ),
            ),
        ],
      );
    },
  );
}

class _MusclePainter extends CustomPainter {
  final double done, need;
  const _MusclePainter(this.done, this.need);

  @override
  void paint(Canvas canvas, Size size) {
    // Hedef her kasta aynı yerde: göz satırları tek bakışta karşılaştırır.
    final goal = size.width * 0.62, y = size.height / 2;
    final w = (goal * done.round() / need).clamp(0.0, size.width);
    RRect bar(double r) => RRect.fromRectAndRadius(Rect.fromLTRB(0, y - 4, r, y + 4), const Radius.circular(4));
    canvas.drawRRect(bar(size.width), Paint()..color = const Color(0x1FEDF7F0));
    if (w > 0) canvas.drawRRect(bar(w), Paint()..shader = const LinearGradient(colors: [Color(0xFF4F8468), GlassColors.mint]).createShader(Rect.fromLTWH(0, 0, w, 1)));
    canvas.drawLine(Offset(goal, 0), Offset(goal, size.height), Paint()..color = const Color(0xFFEDE6DA)..strokeWidth = 2..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(_MusclePainter old) => old.done != done || old.need != need;
}

/// Kilo: soluk noktalar tartı, kalın çizgi gidiş, kesik çizgi hedef.
class WeightCard extends StatelessWidget {
  final List<WeightEntry> log;
  final double goal;
  const WeightCard({super.key, required this.log, required this.goal});

  @override
  Widget build(BuildContext context) {
    if (log.length < 2) {
      return GlassPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${kgText(log.last.kg)} kg', style: GlassType.cardTitle),
            const SizedBox(height: 4),
            Text('Hedefin ${kgText(goal)} kg. Haftada bir iki kez tartıl, gidişin burada çizilir.', style: GlassType.body),
          ],
        ),
      );
    }
    final trend = weightTrend(log);
    final month = trend[log.lastIndexWhere((e) => log.last.at.difference(e.at).inDays >= 28)];
    final perWeek = (trend.last - month) / 4;
    return GlassPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(kgText((trend.last * 10).round() / 10), style: EvenlyText.display.copyWith(fontSize: 40, height: 1)),
              Padding(padding: const EdgeInsets.only(left: 6, bottom: 3), child: Text('kg', style: GlassType.strong(17))),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('${perWeek <= 0 ? '−' : '+'}${kgText((perWeek.abs() * 10).round() / 10)} kg / hafta', style: GlassType.strong(15).copyWith(color: GlassColors.mintText)),
                  Text('hedefe ${kgText(((trend.last - goal) * 10).round() / 10)} kg', style: GlassType.soft),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(height: 158, child: CustomPaint(painter: _WeightPainter(log, trend, goal, GlassType.soft.copyWith(fontSize: 12)))),
          const SizedBox(height: 10),
          Text('Tartı günden güne oynar, çizgi asıl gidişi gösterir.', style: GlassType.soft),
        ],
      ),
    );
  }
}

class _WeightPainter extends CustomPainter {
  final List<WeightEntry> log;
  final List<double> trend;
  final double goal;
  final TextStyle label;
  const _WeightPainter(this.log, this.trend, this.goal, this.label);

  @override
  void paint(Canvas canvas, Size size) {
    final hi = log.map((e) => e.kg).reduce(math.max) + 0.3, lo = goal - 0.6;
    final area = Rect.fromLTRB(2, 4, size.width - 8, size.height - 22);
    final t0 = log.first.at.millisecondsSinceEpoch, span = log.last.at.millisecondsSinceEpoch - t0;
    double x(DateTime d) => area.left + area.width * (d.millisecondsSinceEpoch - t0) / span;
    double y(double kg) => area.bottom - area.height * (kg - lo) / (hi - lo);
    void text(String s, Offset at, {bool end = false, Color? color}) {
      final p = TextPainter(text: TextSpan(text: s, style: label.copyWith(color: color)), textDirection: TextDirection.ltr)..layout();
      p.paint(canvas, end ? at.translate(-p.width, 0) : at);
    }

    final dash = Paint()
      ..color = GlassColors.amber
      ..strokeWidth = 1.5;
    for (var d = area.left; d < area.right; d += 9) {
      canvas.drawLine(Offset(d, y(goal)), Offset(math.min(d + 5, area.right), y(goal)), dash);
    }
    text('Hedef ${kgText(goal)} kg', Offset(area.left, y(goal) - 19), color: GlassColors.amber);
    final path = Path();
    for (final (i, e) in log.indexed) {
      canvas.drawCircle(Offset(x(e.at), y(e.kg)), 2.6, Paint()..color = GlassColors.textSoft.withValues(alpha: 0.42));
      i == 0 ? path.moveTo(x(e.at), y(trend[i])) : path.lineTo(x(e.at), y(trend[i]));
    }
    final fill = Path.from(path)
      ..lineTo(area.right, y(goal))
      ..lineTo(area.left, y(goal))
      ..close();
    canvas.drawPath(
      fill,
      Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [GlassColors.mint.withValues(alpha: 0.26), GlassColors.mint.withValues(alpha: 0)]).createShader(area),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = GlassColors.mint
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    final end = Offset(x(log.last.at), y(trend.last));
    canvas.drawCircle(end, 11, Paint()..color = GlassColors.mint.withValues(alpha: 0.3)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5));
    canvas.drawCircle(end, 5, Paint()..color = const Color(0xFFE6F7EC));
    text(_day(log.first.at), Offset(area.left, size.height - 17));
    text(_day(log.last.at), Offset(size.width, size.height - 17), end: true);
  }

  @override
  bool shouldRepaint(_WeightPainter old) => false;
}

class SessionRow extends StatelessWidget {
  final SessionRecord record;
  final List<ExerciseLog> logs;
  final List<MoveTrend> moves;
  const SessionRow({super.key, required this.record, required this.logs, required this.moves});

  static int records(SessionRecord r, List<MoveTrend> moves) {
    var n = 0;
    for (final m in moves) {
      for (final (i, l) in m.logs.indexed) {
        if (l.index == r.sessionIndex && m.isRecord(i)) n++;
      }
    }
    return n;
  }

  @override
  Widget build(BuildContext context) {
    final mine = logs.where((l) => l.index == record.sessionIndex);
    final best = records(record, moves);
    return GlassTouch(
      borderRadius: BorderRadius.zero,
      onTap: () {},
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 12, 14, 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(record.title, style: GlassType.strong(15)),
                  Text('${DateFormat.MMMEd('tr_TR').format(record.at)} · ${record.seconds ~/ 60} dk · ${mine.fold<int>(0, (s, l) => s + l.sets.length)} set', style: GlassType.soft),
                ],
              ),
            ),
            if (best > 0) Text('$best rekor', style: GlassType.strong(14).copyWith(color: GlassColors.amber)),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right_rounded, color: GlassColors.textSoft, size: 22),
          ],
        ),
      ),
    );
  }
}

Widget _bar(String title) => Padding(
  padding: const EdgeInsets.fromLTRB(8, 4, 20, 0),
  child: Row(children: [const SizedBox(width: 44, height: 44, child: Icon(Icons.arrow_back_rounded, color: EvenlyColors.text)), Text(title, style: GlassType.section)]),
);

/// Tek hareket: basamağı, gidişi ve bütün setleri.
class MoveScreen extends StatelessWidget {
  final MoveTrend move;
  final List<Exercise> ladder;
  final Map<String, MoveTrend> trends;
  const MoveScreen({super.key, required this.move, required this.ladder, required this.trends});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final last = move.logs.reversed.toList();
    final bestAt = move.tops.indexWhere((s) => power(s) == move.tops.map(power).reduce(math.max));
    final total = move.logs.fold<int>(0, (s, l) => s + l.sets.fold<int>(0, (a, x) => a + x.amount));
    return GlassAtmosphere(
      child: SafeArea(
        top: false,
        bottom: false,
        child: ListView(
          padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top, bottom: 40),
          children: [
            Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 52),
                  child: SizedBox(height: PlayerPicture.figureHeight(move.exercise.id, w) + 18, child: PlayerPicture(exercise: move.exercise, tint: _tint, animate: false)),
                ),
                _bar(move.exercise.name.of('tr')),
              ],
            ),
            _page(
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _Stat('${move.tops[bestAt].amount}', 'en iyi setin', _day(move.logs[bestAt].at), hot: true)),
                  Expanded(child: _Stat(move.change.split(' ').first, 'tekrar arttı', 'ilk günden beri')),
                  Expanded(child: _Stat('$total', 'tekrar yaptın', '${move.logs.length} antrenmanda')),
                ],
              ),
              top: 8,
            ),
            _page(
              EvTrendChart(
                points: [for (final (i, l) in move.logs.indexed) (l.at, move.tops[i].amount.toDouble())],
                format: (v) => '${v.round()} tekrar',
                axis: (v) => '${v.round()}',
                color: GlassColors.mint,
                height: 150,
              ),
              top: 22,
            ),
            const GlassSection('Basamağın', subtitle: 'Hazır olunca bir sonrakine geçersin.'),
            LadderRow(ladder: ladder, current: move.exercise.id, trends: trends),
            const GlassSection('Setlerin', subtitle: 'Renkli olan, o güne kadarki en iyi setin.'),
            _page(
              GlassGroup(
                dividerInset: 18,
                children: [
                  for (final l in last.take(6))
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
                      child: Row(
                        children: [
                          SizedBox(width: 62, child: Text(_day(l.at), style: GlassType.soft)),
                          for (final s in l.sets) SetChip(s, best: s == topSet(l) && move.isRecord(move.logs.indexOf(l)) && identical(s, topSet(l))),
                          const Spacer(),
                          _Versus(move.versusLast(move.logs.indexOf(l))),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String value, label, note;
  final bool hot;
  const _Stat(this.value, this.label, this.note, {this.hot = false});
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(value, style: EvenlyText.display.copyWith(fontSize: 34, height: 1.1, color: hot ? GlassColors.mintText : EvenlyColors.text)),
      Text(label, style: GlassType.strong(14)),
      Text(note, style: GlassType.soft.copyWith(fontSize: 12)),
    ],
  );
}

/// Bir önceki sefere göre fark; artış yeşil, gerisi sakin.
class _Versus extends StatelessWidget {
  final String text;
  const _Versus(this.text);
  @override
  Widget build(BuildContext context) =>
      Text(text, style: text.startsWith('+') ? GlassType.strong(13).copyWith(color: GlassColors.mintText) : GlassType.soft);
}

class SetChip extends StatelessWidget {
  final SetResult set;
  final bool best;
  final String? unit;
  const SetChip(this.set, {super.key, this.best = false, this.unit});
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(right: 6),
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(10),
      color: best ? GlassColors.amber.withValues(alpha: 0.22) : const Color(0x1AEDF7F0),
    ),
    child: Text(
      set.kg == null ? '${set.amount}${unit ?? ''}' : '${kgText(set.kg!)} × ${set.amount}',
      style: GlassType.strong(14).copyWith(color: best ? GlassColors.amber : null),
    ),
  );
}

/// Aynı hareketin kolaydan zora basamakları: geçilen, bugünkü, sıradaki.
class LadderRow extends StatelessWidget {
  final List<Exercise> ladder;
  final String current;
  final Map<String, MoveTrend> trends;
  const LadderRow({super.key, required this.ladder, required this.current, required this.trends});

  @override
  Widget build(BuildContext context) {
    final here = ladder.indexWhere((e) => e.id == current);
    return SizedBox(
      height: 146,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: GlassSpace.page),
        controller: ScrollController(initialScrollOffset: math.max(0, here * 126 - 160)),
        scrollDirection: Axis.horizontal,
        itemCount: ladder.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final e = ladder[i], t = trends[e.id];
          final now = i == here;
          final note = now ? 'Buradasın' : (t != null ? 'Geçtin · en iyi ${t.last.amount}' : (i < here ? 'Daha kolay' : 'Sıradaki'));
          return Opacity(
            opacity: i > here ? 0.62 : 1,
            child: SizedBox(
              width: 116,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(17), border: Border.all(color: now ? GlassColors.mint : Colors.transparent, width: 2)),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(13),
                      child: Image.asset(EvenlyAssets.exercise(e.id).path, width: 108, height: 81, fit: BoxFit.cover),
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(e.name.of('tr'), maxLines: 2, style: GlassType.strong(13).copyWith(height: 1.2)),
                  Text(note, style: GlassType.soft.copyWith(fontSize: 12, color: now ? GlassColors.mintText : null)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Tek antrenman: o gün hangi harekette hangi setler yapıldı.
class SessionScreen extends StatelessWidget {
  final SessionRecord record;
  final List<ExerciseLog> logs;
  final List<MoveTrend> moves;
  final Map<String, Exercise> exercises;
  const SessionScreen({super.key, required this.record, required this.logs, required this.moves, required this.exercises});

  @override
  Widget build(BuildContext context) {
    final mine = logs.where((l) => l.index == record.sessionIndex).toList();
    final lifted = mine.fold<double>(0, (s, l) => s + l.sets.fold<double>(0, (a, x) => a + (x.kg ?? 0) * x.amount));
    return GlassAtmosphere(
      child: SafeArea(
        top: false,
        bottom: false,
        child: ListView(
          padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top, bottom: 40),
          children: [
            _bar(DateFormat.MMMMEEEEd('tr_TR').format(record.at)),
            _page(Text(record.title, style: GlassType.hero), top: 10),
            if (SessionRow.records(record, moves) > 0)
              _page(Text('${SessionRow.records(record, moves)} harekette en iyi setini yaptın', style: GlassType.strong(15).copyWith(color: GlassColors.amber)), top: 2),
            _page(
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _Stat('${record.seconds ~/ 60}', 'dakika', '${mine.length} hareket')),
                  Expanded(child: _Stat('${mine.fold<int>(0, (s, l) => s + l.sets.length)}', 'set', 'hepsi tamam')),
                  Expanded(child: _Stat('${lifted.round()}', 'kg kaldırdın', 'toplam')),
                ],
              ),
              top: 14,
            ),
            const SizedBox(height: 22),
            _page(
              GlassGroup(
                dividerInset: 14,
                children: [
                  for (final l in mine)
                    () {
                      final m = moves.firstWhere((m) => m.exercise.id == l.exerciseId);
                      final record = m.isRecord(m.logs.indexOf(l));
                      final top = topSet(l);
                      return Padding(
                        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                        child: Row(
                          children: [
                            ExerciseThumb(m.exercise, width: 76),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(child: Text(m.exercise.name.of('tr').replaceFirst('Dumbbell ', ''), style: GlassType.strong(15))),
                                      _Versus(m.versusLast(m.logs.indexOf(l))),
                                    ],
                                  ),
                                  const SizedBox(height: 7),
                                  Row(children: [for (final s in l.sets) SetChip(s, best: record && identical(s, top), unit: l.timed ? ' sn' : null)]),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
