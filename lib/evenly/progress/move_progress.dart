import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constants/count_text.dart';
import '../../features/body/application/body_state.dart';
import '../../features/body/data/body_content.dart';
import '../../features/body/domain/body_models.dart';
import '../../features/body/domain/body_regions.dart';
import '../../features/body/domain/journey_v2/performance.dart';
import '../../features/body/domain/journey_v2/volume.dart' show compoundPatterns, setShare;
import '../../features/body/domain/set_tracking.dart';
import '../../features/body/domain/strength.dart';
import '../../features/body/ui/body_common.dart' show ExerciseThumb;
import '../../features/body/ui/exercise_detail_screen.dart';
import '../../features/body/ui/player_picture.dart';
import '../../features/body/ui/set_entry.dart' show changeText, fromToLabel, kgLabel, kgNumber, setLabel;
import '../glass/evenly_glass.dart';
import '../theme/evenly_theme.dart';
import '../widgets/ev_trend_chart.dart';
import '../widgets/evenly_widgets.dart';
import '../widgets/glass_header.dart';
import '../widgets/word_text.dart';

/// Kişinin hareket kayıtlarından çıkan her şey; İlerleme sayfaları aynı hesabı okur.
class MoveBook {
  final Map<String, Exercise> library;

  /// En çok gelişen önce (bkz. [MoveTrend.of]).
  final List<MoveTrend> moves;
  final SessionLogs _sessions;
  final Map<String, MoveTrend> _byId;
  final List<ExerciseLog> _log;
  MoveBook._(this.library, this.moves, this._sessions, this._log) : _byId = {for (final m in moves) m.exercise.id: m};

  factory MoveBook.of(BodyProgress p, Map<String, Exercise> library) => MoveBook._(
    library,
    MoveTrend.of(p.exerciseLog, library),
    SessionLogs([for (final r in p.bodyHistory) (r.at, r.programId == BodyProgress.journeyId)], p.exerciseLog),
    p.exerciseLog,
  );

  static MoveBook watch(BuildContext context) => MoveBook.of(context.watch<BodyProgress>(), context.watch<BodyContent>().exercises);

  MoveTrend? move(String id) => _byId[id];
  MovePoint? _point(ExerciseLog l) => _byId[l.exerciseId]?.all.where((p) => p.at == l.at).firstOrNull;

  /// Antrenmanda yapılan hareketler; gerçek seti yazılmamış olanda kayıt null.
  List<(ExerciseLog, MovePoint?)> session(SessionRecord r) {
    final seen = <String>{};
    return [
      for (final l in _sessions.of(r.at))
        if (library[l.exerciseId] != null)
          // Yarım kalıp sürdürülen seansta aynı hareketin ikinci parçası ilkinin içindedir.
          if (_point(l) case final p when p != null || !seen.contains(l.exerciseId))
            if (seen.add(l.exerciseId) || p != null) (l, p),
    ];
  }

  MuscleSets muscleSets(DateTime now) => muscleSetsOf(_log, library, now);

  /// [r]'nin geçmişi: gün gün hareketleri, yeniden eskiye. Bölgeyi doğrudan çalıştıranlar önce,
  /// ona yalnız yardım edenler (şınavda triceps) sonra gelir.
  RegionHistory region(BodyRegion r) {
    double share(String id) => library[id] == null ? 0 : setShare(library[id]!)[r.group] ?? 0;
    final days = <DateTime, List<RegionMove>>{};
    for (final l in _log.toList()..sort((a, b) => b.at.compareTo(a.at))) {
      if (l.skipped || l.setsDone <= 0 || share(l.exerciseId) == 0) continue;
      (days[DateTime(l.at.year, l.at.month, l.at.day)] ??= []).add((log: l, point: _point(l), helped: share(l.exerciseId) < 1));
    }
    int byHelp(RegionMove a, RegionMove b) => (a.helped ? 1 : 0) - (b.helped ? 1 : 0);
    return RegionHistory([
      for (final m in moves) if (share(m.exercise.id) == 1) m,
      for (final m in moves) if (share(m.exercise.id) > 0 && share(m.exercise.id) < 1) m,
    ], [
      for (final d in days.entries)
        (
          at: d.key,
          moves: [
            // Yarım kalıp sürdürülen antrenmanda hareketin ikinci parçası ilkinin içindedir.
            for (final m in d.value) if (m.point != null || !d.value.any((o) => o != m && o.point != null && o.log.exerciseId == m.log.exerciseId)) m,
          ]..sort(byHelp),
        ),
    ]);
  }

  int records(SessionRecord r) => session(r).where((e) => e.$2?.record ?? false).length;
}

/// Bölge geçmişindeki tek hareket. [point] null: gerçek seti yazılmamış; [helped]: bölge yardımcı oldu.
typedef RegionMove = ({ExerciseLog log, MovePoint? point, bool helped});

class RegionHistory {
  final List<MoveTrend> moves;
  final List<({DateTime at, List<RegionMove> moves})> days;
  const RegionHistory(this.moves, this.days);

  bool get hasRecord => days.any((d) => d.moves.any((m) => m.point?.record ?? false));
}

/// Bir hareketin sayfasını açar.
void openMove(BuildContext context, String id) => Navigator.of(context).push(EvPageRoute(builder: (_) => MoveScreen(id: id)));

String _unit(BuildContext context, bool timed) => (timed ? 'ev.unit.sec' : 'ev.unit.reps').tr(args: ['']).trim();

/// Başladığı gün → bugün.
String fromToText(MoveTrend m, String lang) => fromToLabel(m.first, m.now, lang, timed: m.timed);

/// İlerleme'nin ilk görüntüsü: en çok gelişen hareket, başladığı ve bugünkü sayı.
/// Henüz gelişim yoksa en iyi set, geçilecek hedef olarak durur.
class HeroGain extends StatelessWidget {
  final MoveTrend move;
  final bool improved;
  final DateTime now;
  const HeroGain({super.key, required this.move, required this.improved, required this.now});

  /// Gösterilecek hareket: en çok gelişen; yoksa bugünkü programın ana hareketi, ağırlıklı
  /// olan önce.
  static (MoveTrend, bool)? pick(List<MoveTrend> moves, DateTime now) {
    final best = mostImproved(moves, now);
    if (best != null) return (best, true);
    if (moves.isEmpty) return null;
    int rank(MoveTrend m) =>
        (m.isCurrent(now) ? 0 : 8) + (m.timed ? 4 : 0) + (compoundPatterns.contains(m.exercise.pattern) ? 0 : 2) + (m.loaded ? 0 : 1);
    final by = moves.toList()..sort((a, b) => rank(a) != rank(b) ? rank(a).compareTo(rank(b)) : b.points.length.compareTo(a.points.length));
    return (by.first, false);
  }

  static const _tint = Color(0xFF7FB496);

  @override
  Widget build(BuildContext context) {
    final lang = evLang(context);
    final name = move.exercise.name.of(lang);
    final overline = (improved ? 'ev.progress.heroBest' : 'ev.progress.heroStart').tr();
    final weeks = math.max(1, (now.difference(move.points.first.at).inDays / 7).round());
    final top = improved ? move.now : move.best.top;
    final kgNow = top.kg != null && (!improved || move.change.isKg);
    final unit = kgNow ? 'kg' : _unit(context, move.timed);
    String number(SetResult s) => kgNow ? kgNumber(s.kg!, lang) : '${s.amount}';
    // Ağırlık öne çıkınca tekrar, tekrar öne çıkınca ağırlık yanında yazılır.
    final beside = kgNow ? '× ${top.amount}' : (top.kg == null ? null : 'ev.progress.withKg'.tr(args: [kgLabel(top.kg!, lang)]));
    final note = improved ? countText('ev.progress.inWeeks', weeks) : 'ev.progress.heroBeat'.tr();
    final big = EvenlyText.display.copyWith(fontSize: 72, height: 1, letterSpacing: -3, color: GlassColors.mintText);
    final numbers = FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (improved) ...[
            Text(number(move.first), style: big.copyWith(fontSize: 44, letterSpacing: -1.5, color: const Color(0xFFB3C5B9))),
            const Padding(padding: EdgeInsets.fromLTRB(10, 0, 10, 9), child: Icon(Icons.arrow_forward_rounded, size: 24, color: GlassColors.textSoft)),
          ],
          Text(number(top), style: big),
          const SizedBox(width: 10),
        ],
      ),
    );
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [Text([unit, if (beside != null) beside].join(' '), style: GlassType.strong(17)), Text(note, style: GlassType.soft)],
    );
    final spark =
        improved && move.points.length > 1
            ? SizedBox(width: 92, height: 56, child: CustomPaint(painter: SparkPainter([for (final p in move.points) strengthOf(p.top)], strong: true)))
            : null;
    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth, inner = w - 2 * GlassSpace.page;
        final aboveH = 14 + glassTextHeight(context, [(overline, GlassType.soft)], inner) + glassTextHeight(context, [(name, GlassType.hero)], inner);
        final picture = Size(w, PlayerPicture.figureHeight(move.exercise.id, w) + 14);
        // Ayakta duran da kolunu kaldıran da adın hemen altında başlar, ada değmez.
        final pictureTop = aboveH + 8 - PlayerPicture.stillTop(move.exercise.id, picture);
        final roomy = glassRoomy(context, w, 370);
        return Semantics(
          button: true,
          label: '$overline. ${improved ? 'ev.progress.fromTo'.tr(args: [name, setLabel(move.first, lang, timed: move.timed), setLabel(top, lang, timed: move.timed)]) : '$name, ${setLabel(top, lang, timed: move.timed)}'}. $note',
          excludeSemantics: true,
          onTap: () => openMove(context, move.exercise.id),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => openMove(context, move.exercise.id),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // Kişi arkadadır: stüdyonun duvarı başlığın, zemini sayıların altına sürer.
                Positioned(top: pictureTop, left: 0, right: 0, height: picture.height, child: PlayerPicture(exercise: move.exercise, tint: _tint, animate: false)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: GlassSpace.page),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 14),
                      Text(overline, style: GlassType.soft, maxLines: 2),
                      WordText(name, style: GlassType.hero),
                      SizedBox(height: pictureTop + picture.height - aboveH + 8),
                      if (roomy)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            ConstrainedBox(constraints: BoxConstraints(maxWidth: inner * 0.52), child: numbers),
                            Expanded(child: Padding(padding: const EdgeInsets.only(bottom: 6), child: words)),
                            if (spark != null) spark,
                          ],
                        )
                      else ...[numbers, const SizedBox(height: 4), words],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Küçük gidiş çizgisi; son nokta parlar.
class SparkPainter extends CustomPainter {
  final List<double> v;
  final bool strong;
  const SparkPainter(this.v, {this.strong = false});

  @override
  void paint(Canvas canvas, Size size) {
    if (v.isEmpty) return;
    final lo = v.reduce(math.min), hi = v.reduce(math.max);
    final r = strong ? 5.0 : 3.0;
    final area = Rect.fromLTRB(r, r + 2, size.width - r - 2, size.height - r - 2);
    final at = [
      for (final (i, x) in v.indexed)
        Offset(area.left + area.width * i / math.max(1, v.length - 1), hi == lo ? area.center.dy : area.bottom - area.height * (x - lo) / (hi - lo)),
    ];
    canvas.drawPath(
      Path()..addPolygon(at, false),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strong ? 3 : 2
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..shader = LinearGradient(colors: [GlassColors.mint.withValues(alpha: 0.35), GlassColors.mint]).createShader(Offset.zero & size),
    );
    canvas.drawCircle(
      at.last,
      r * 2.2,
      Paint()
        ..color = GlassColors.mint.withValues(alpha: 0.28)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r),
    );
    canvas.drawCircle(at.last, r, Paint()..color = const Color(0xFFE6F7EC));
  }

  @override
  bool shouldRepaint(SparkPainter old) => old.v != v || old.strong != strong;
}

/// Bir hareketin satırı: başladığı ve bugünkü hali, farkı.
class MoveRow extends StatelessWidget {
  final MoveTrend move;
  const MoveRow({super.key, required this.move});

  @override
  Widget build(BuildContext context) {
    final lang = evLang(context), m = move;
    final name = m.exercise.name.of(lang), many = m.points.length > 1;
    final value = many ? fromToText(m, lang) : setLabel(m.now, lang, timed: m.timed);
    final change = many ? changeText(m.change, lang, timed: m.timed) : 'ev.progress.firstLog'.tr();
    final up = many && m.change.value > 0;
    final delta = Text(change, textAlign: TextAlign.end, style: up ? GlassType.strong(15).copyWith(color: GlassColors.mintText) : GlassType.soft);
    return Semantics(
      button: true,
      label:
          many
              ? '${'ev.progress.fromTo'.tr(args: [name, setLabel(m.first, lang, timed: m.timed), setLabel(m.now, lang, timed: m.timed)])}. $change'
              : '$name, $value. $change',
      excludeSemantics: true,
      onTap: () => openMove(context, m.exercise.id),
      child: GlassTouch(
        borderRadius: BorderRadius.zero,
        onTap: () => openMove(context, m.exercise.id),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 16, 10),
          child: LayoutBuilder(
            builder: (context, c) {
              // Dar ekranda çizgi, büyük yazıda fark da ada yer açar.
              final chart = many && glassRoomy(context, c.maxWidth, 330), beside = glassRoomy(context, c.maxWidth, 280);
              return Row(
                children: [
                  ExerciseThumb(m.exercise, width: 68),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        WordText(name, style: GlassType.strong(15).copyWith(height: 1.3)),
                        const SizedBox(height: 1),
                        Text(value, style: GlassType.soft),
                        if (!beside) delta,
                      ],
                    ),
                  ),
                  if (chart) ...[
                    const SizedBox(width: 10),
                    SizedBox(width: 44, height: 28, child: CustomPaint(painter: SparkPainter([for (final p in m.points) strengthOf(p.top)]))),
                  ],
                  if (beside) ...[const SizedBox(width: 10), ConstrainedBox(constraints: BoxConstraints(minWidth: 52, maxWidth: c.maxWidth * 0.26), child: delta)],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Başlık ve sağda kısa değer; dokununca sayfası açılır.
class ProgressRow extends StatelessWidget {
  final String title;
  final String? value;
  final bool hot;
  final VoidCallback onTap;
  const ProgressRow(this.title, {super.key, this.value, this.hot = false, required this.onTap});

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: true,
      child: GlassTouch(
        borderRadius: BorderRadius.zero,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 14, 14),
          child: Row(
            children: [
              Expanded(
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 12,
                  children: [
                    Text(title, style: GlassType.strong(15)),
                    if (value != null) Text(value!, style: hot ? GlassType.strong(14).copyWith(color: GlassColors.amber) : GlassType.soft),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right_rounded, color: GlassColors.textSoft, size: 22),
            ],
          ),
        ),
      ),
    ),
  );
}

enum _MoveFilter { all, kg, body }

/// Kişinin yaptığı bütün hareketler; en çok gelişen önce.
class AllMovesScreen extends StatefulWidget {
  const AllMovesScreen({super.key});

  @override
  State<AllMovesScreen> createState() => _AllMovesScreenState();
}

class _AllMovesScreenState extends State<AllMovesScreen> {
  _MoveFilter _filter = _MoveFilter.all;

  @override
  Widget build(BuildContext context) {
    final all = MoveBook.watch(context).moves, now = DateTime.now();
    final both = all.any((m) => m.loaded) && all.any((m) => !m.loaded);
    final list = all.where((m) => !both || _filter == _MoveFilter.all || m.loaded == (_filter == _MoveFilter.kg)).toList();
    final current = list.where((m) => m.isCurrent(now)).toList(), old = list.where((m) => !m.isCurrent(now)).toList();
    Widget group(List<MoveTrend> l) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: GlassSpace.page),
      child: GlassGroup(dividerInset: 96, children: [for (final m in l) MoveRow(key: ValueKey(m.exercise.id), move: m)]),
    );
    return EvPage(
      title: 'ev.progress.allMoves'.tr(),
      child: ListView(
        padding: const EdgeInsets.only(top: 4, bottom: 32),
        children: [
          Padding(padding: const EdgeInsets.symmetric(horizontal: GlassSpace.page), child: Text('ev.progress.movesNote'.tr(), style: GlassType.soft)),
          const SizedBox(height: 14),
          if (both) ...[
            GlassChoiceRail<_MoveFilter>(
              items: [
                (_MoveFilter.all, 'ev.progress.filterAll'.tr(), null),
                (_MoveFilter.kg, 'ev.progress.filterKg'.tr(), null),
                (_MoveFilter.body, 'ev.progress.filterBody'.tr(), null),
              ],
              selected: _filter,
              onChanged: (f) => setState(() => _filter = f),
            ),
            const SizedBox(height: 14),
          ],
          if (current.isNotEmpty) ...[if (old.isNotEmpty) GlassSection('ev.progress.movesNow'.tr()), group(current)],
          if (old.isNotEmpty) ...[if (current.isNotEmpty) GlassSection('ev.progress.movesOld'.tr()), group(old)],
        ],
      ),
    );
  }
}

/// Tek hareket: en iyi seti, gidişi, kolaydan zora basamağı ve bütün setleri.
class MoveScreen extends StatefulWidget {
  final String id;
  const MoveScreen({super.key, required this.id});

  @override
  State<MoveScreen> createState() => _MoveScreenState();
}

class _MoveScreenState extends State<MoveScreen> {
  bool _reps = false;
  int _shown = 8;

  static List<Exercise> _ladder(Exercise e, Map<String, Exercise> ex) {
    final out = [e];
    for (var x = ex[e.easier]; x != null && !out.contains(x); x = ex[x.easier]) {
      out.insert(0, x);
    }
    for (var x = ex[e.harder]; x != null && !out.contains(x); x = ex[x.harder]) {
      out.add(x);
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final book = MoveBook.watch(context), m = book.move(widget.id), e = book.library[widget.id];
    if (e == null || m == null) return EvPage(title: e?.name.of(evLang(context)), child: const SizedBox.shrink());
    final lang = evLang(context), locale = context.locale.toString();
    final ladder = _ladder(e, book.library), best = m.best, list = m.all.reversed.toList();
    final asKg = m.loaded && !_reps;
    final many = m.points.length > 1;
    Widget page(Widget child, {double top = 0}) => Padding(padding: EdgeInsets.fromLTRB(GlassSpace.page, top, GlassSpace.page, 0), child: child);
    final w = MediaQuery.sizeOf(context).width;
    return EvPage(
      title: e.name.of(lang),
      behindBar: true,
      child: ListView(
        padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top + EvPage.barHeight, bottom: 32),
        children: [
          SizedBox(height: PlayerPicture.figureHeight(e.id, w) + 18, child: PlayerPicture(exercise: e, tint: HeroGain._tint, animate: false)),
          page(
            StatRow([
              (
                m.loaded ? kgLabel(best.top.kg!, lang) : setLabel(best.top, lang, timed: m.timed),
                'ev.progress.heroStart'.tr(),
                [if (m.loaded) countText('ev.unit.reps', best.top.amount), evDay(best.at, locale)].join(', '),
              ),
              if (many) (changeText(m.change, lang, timed: m.timed), 'ev.progress.statSince'.tr(), evDay(m.points.first.at, locale)),
              ('${m.all.length}', countText('ev.progress.sessions', m.all.length), null),
            ]),
            top: 10,
          ),
          if (many) ...[
            if (m.loaded)
              Padding(
                padding: const EdgeInsets.only(top: 20),
                child: GlassChoiceRail<bool>(
                  items: [(false, 'ev.progress.chartKg'.tr(), null), (true, 'ev.progress.chartReps'.tr(), null)],
                  selected: _reps,
                  onChanged: (v) => setState(() => _reps = v),
                ),
              ),
            page(
              EvTrendChart(
                key: ValueKey(asKg),
                points: [for (final p in m.points) (p.at, asKg ? p.top.kg! : p.top.amount.toDouble())],
                format: (v) => asKg ? kgLabel(v, lang) : (m.timed ? 'ev.unit.sec'.tr(args: ['${v.round()}']) : countText('ev.unit.reps', v.round())),
                axis: (v) => asKg ? kgNumber(v, lang) : '${v.round()}',
                color: GlassColors.mint,
                semanticsLabel: e.name.of(lang),
              ),
              top: 16,
            ),
          ] else
            page(Text('ev.progress.chartOne'.tr(), style: GlassType.body), top: 18),
          if (m.loaded && e.equipment.contains(Equipment.dumbbell)) page(Text('ev.progress.perDumbbell'.tr(), style: GlassType.soft), top: 10),
          if (ladder.length > 1) ...[GlassSection('ev.progress.ladder'.tr()), _LadderRow(ladder: ladder, current: e.id, book: book)],
          GlassSection('ev.progress.sets'.tr(), subtitle: m.all.any((p) => p.record) ? 'ev.progress.setsNote'.tr() : null),
          page(
            GlassGroup(
              dividerInset: 18,
              children: [
                for (final p in list.take(_shown))
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
                    child: SetsLine(leading: Text(evDay(p.at, locale), style: GlassType.soft), point: p, change: m.versusLast(p)),
                  ),
              ],
            ),
          ),
          if (list.length > _shown) page(Center(child: EvTextButton('ev.progress.showOlder'.tr(), onPressed: () => setState(() => _shown += 30))), top: 8),
          page(
            GlassGroup(
              children: [ProgressRow('ev.ex.how'.tr(), onTap: () => Navigator.of(context).push(EvPageRoute(builder: (_) => ExerciseDetailScreen(exercise: e))))],
            ),
            top: GlassSpace.block,
          ),
        ],
      ),
    );
  }
}

/// "21 Ara"; geçen yılın kaydında yıl da yazar.
String evDay(DateTime d, String locale) => (d.year == DateTime.now().year ? DateFormat.MMMd(locale) : DateFormat.yMMMd(locale)).format(d);

/// Yan yana büyük sayılar: değer, ne olduğu, küçük not. Dar yerde alt alta iner.
class StatRow extends StatelessWidget {
  final List<(String, String, String?)> stats;
  const StatRow(this.stats, {super.key});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final cols = glassRoomy(context, c.maxWidth, 330) ? stats.length : 2;
      final w = (c.maxWidth - 14 * (cols - 1)) / cols;
      return Wrap(
        spacing: 14,
        runSpacing: 14,
        children: [
          for (final (i, (value, label, note)) in stats.indexed)
            SizedBox(
              width: w,
              child: MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Uzun değer küçülür ama adlar aynı hizada kalır.
                    SizedBox(
                      height: MediaQuery.textScalerOf(context).scale(30) * 1.2,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(value, style: EvenlyText.display.copyWith(fontSize: 30, height: 1.15, color: i == 0 ? GlassColors.mintText : EvenlyColors.text)),
                      ),
                    ),
                    WordText(label, style: GlassType.strong(14)),
                    if (note != null) Text(note, style: GlassType.soft.copyWith(fontSize: 12)),
                  ],
                ),
              ),
            ),
        ],
      );
    },
  );
}

/// Bir günün setleri ve önceki sefere göre farkı.
class SetsLine extends StatelessWidget {
  final Widget leading;
  final MovePoint point;
  final SetChange? change;
  const SetsLine({super.key, required this.leading, required this.point, required this.change});

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: LayoutBuilder(
      builder: (context, c) {
        final versus = change == null ? null : VersusText(change!, timed: point.timed);
        // Dar yerde fark setlerin altına iner; hareketin adı bölünmez.
        final beside = glassRoomy(context, c.maxWidth, 200);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: leading), if (versus != null && beside) ...[const SizedBox(width: 10), versus]]),
            const SizedBox(height: 7),
            SetChips(point),
            if (versus != null && !beside) Padding(padding: const EdgeInsets.only(top: 6), child: versus),
          ],
        );
      },
    ),
  );
}

/// Önceki sefere göre fark; artış yeşil, gerisi sakin.
class VersusText extends StatelessWidget {
  final SetChange change;
  final bool timed;
  const VersusText(this.change, {super.key, this.timed = false});

  @override
  Widget build(BuildContext context) => Text(
    changeText(change, evLang(context), timed: timed),
    style: change.value > 0 ? GlassType.strong(13).copyWith(color: GlassColors.mintText) : GlassType.soft,
  );
}

/// Setler sırasıyla; o güne kadarki en iyi set renkli.
class SetChips extends StatelessWidget {
  final MovePoint point;
  const SetChips(this.point, {super.key});

  @override
  Widget build(BuildContext context) {
    final lang = evLang(context), top = point.sets.indexOf(point.top);
    final style = switch (point.style) { RepStyle.normal => null, RepStyle.slow => 'ev.unit.slowReps', RepStyle.pause => 'ev.unit.pauseReps' };
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final (i, s) in point.sets.indexed)
          Semantics(
            label: setLabel(s, lang, timed: point.timed),
            excludeSemantics: true,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: point.record && i == top ? GlassColors.amber.withValues(alpha: 0.22) : const Color(0x1AEDF7F0),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                child: Text(
                  s.kg != null ? '${kgLabel(s.kg!, lang)} × ${s.amount}' : (point.timed ? 'ev.unit.sec'.tr(args: ['${s.amount}']) : '${s.amount}'),
                  style: GlassType.strong(14).copyWith(color: point.record && i == top ? GlassColors.amber : null),
                ),
              ),
            ),
          ),
        if (style != null) Text(style.tr(args: ['']).trim(), style: GlassType.soft.copyWith(fontSize: 12)),
      ],
    );
  }
}

/// Aynı hareketin kolayı ve zoru (içerikteki sıra); dokununca hareketin anlatımı açılır.
class _LadderRow extends StatefulWidget {
  final List<Exercise> ladder;
  final String current;
  final MoveBook book;
  const _LadderRow({required this.ladder, required this.current, required this.book});

  @override
  State<_LadderRow> createState() => _LadderRowState();
}

class _LadderRowState extends State<_LadderRow> {
  static const _w = 116.0;
  late final int here = widget.ladder.indexWhere((e) => e.id == widget.current);
  // Bugünkü basamak, bir öncekiyle birlikte görünür.
  late final _scroll = ScrollController(initialScrollOffset: math.max(0, (here - 1) * (_w + 10)));

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ladder = widget.ladder, book = widget.book, lang = evLang(context);
    final name = GlassType.strong(13).copyWith(height: 1.2), small = GlassType.soft.copyWith(fontSize: 12);
    String note(int i) {
      final m = book.move(ladder[i].id);
      if (i == here) return 'ev.progress.ladderHere'.tr();
      if (m != null) return 'ev.progress.ladderBest'.tr(args: [setLabel(m.best.top, lang, timed: m.timed)]);
      return (i < here ? 'ev.progress.ladderEasier' : 'ev.progress.ladderHarder').tr();
    }

    final h =
        85 +
        7 +
        glassTextHeight(context, [for (final e in ladder) (e.name.of(lang), name)], _w, maxLines: 3) +
        glassTextHeight(context, [for (var i = 0; i < ladder.length; i++) (note(i), small)], _w, maxLines: 3);
    return SizedBox(
      height: h + 4,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: GlassSpace.page),
        controller: _scroll,
        scrollDirection: Axis.horizontal,
        itemCount: ladder.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final e = ladder[i], now = i == here;
          return MergeSemantics(
            child: Semantics(
              button: !now,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: now ? null : () => Navigator.of(context).push(EvPageRoute(builder: (_) => ExerciseDetailScreen(exercise: e))),
                child: SizedBox(
                  width: _w,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: now ? GlassColors.mint : Colors.transparent, width: 2)),
                        child: Padding(padding: const EdgeInsets.all(2), child: ExerciseThumb(e, width: 108)),
                      ),
                      const SizedBox(height: 7),
                      WordText(e.name.of(lang), maxLines: 3, style: name),
                      WordText(note(i), maxLines: 3, style: small.copyWith(color: now ? GlassColors.mintText : null)),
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
}
