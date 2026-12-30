import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';

import '../../constants/count_text.dart';
import '../../core/calendar.dart';
import '../../features/body/domain/body_regions.dart';
import '../../features/body/domain/session_maker.dart' show MakerMode;
import '../../features/body/domain/strength.dart';
import '../../features/body/ui/focus/region_figure.dart';
import '../../features/body/ui/body_common.dart' show ExerciseThumb;
import '../../features/body/ui/make_session_data.dart' show MakeDraft, BodyRegionUi, dayLabel;
import '../../features/body/ui/make_session_screen.dart';
import '../access/body_v2_access.dart';
import '../glass/evenly_glass.dart';
import '../widgets/evenly_widgets.dart';
import '../widgets/glass_header.dart';
import '../widgets/word_text.dart';
import 'move_progress.dart';
import 'muscle_grid.dart';

/// "Bölge Bölge Çalış"ı [r] seçili açar.
void trainRegion(BuildContext context, BodyRegion r) {
  if (BodyV2Access.on) {
    MakeDraft.of(context, MakerMode.region)
      ..regions = [r]
      ..partial.clear();
  }
  MakeSessionScreen.open(context, MakerMode.region);
}

void openRegion(BuildContext context, BodyRegion r, {bool train = true}) =>
    Navigator.of(context).push(EvPageRoute(builder: (_) => RegionScreen(region: r, train: train)));

/// Kişinin kasları dönen vücutta: çok çalışan bölge parlak, çalışmayan sönüktür. Işık yapılan
/// seti gösterir, kasın büyüdüğünü söylemez (K-65). Dokunulan bölgenin son çalışmaları altta açılır.
class MuscleMap extends StatefulWidget {
  final MoveBook book;
  final MuscleSets sets;
  const MuscleMap({super.key, required this.book, required this.sets});

  /// Hiç kayıt yokken vücut olduğu gibi durur; karanlık bir vücut kişiyi geride göstermez.
  static Map<BodyRegion, double> lightOf(MuscleSets s) {
    final most = s.sets.values.fold<double>(0, math.max);
    return {
      for (final r in BodyRegion.values)
        if ((s.sets[r.group] ?? 0) > 0) r: 0.2 + 0.8 * s.sets[r.group]! / most,
    };
  }

  @override
  State<MuscleMap> createState() => _MuscleMapState();
}

class _MuscleMapState extends State<MuscleMap> {
  static const _slot = 'muscle-map';
  late BodyRegion? _on = BodyRegion.parse(PageStorage.maybeOf(context)?.readState(context, identifier: _slot));

  final _card = GlobalKey();

  void _tap(BodyRegion r) {
    setState(() => _on = _on == r ? null : r);
    PageStorage.maybeOf(context)?.writeState(context, _on?.name, identifier: _slot);
    if (_on != null) WidgetsBinding.instance.addPostFrameCallback((_) => _bringCard());
  }

  /// Açılan kart ekranın altında kalmasın: sayfa, vücut da görünürken kartın başına kadar kayar.
  void _bringCard() {
    final box = _card.currentContext?.findRenderObject() as RenderBox?, at = mounted ? Scrollable.maybeOf(context)?.position : null;
    if (box == null || at == null) return;
    final h = MediaQuery.sizeOf(context).height, by = box.localToGlobal(Offset.zero).dy - h * 0.6;
    if (by <= 0) return;
    // Kart açılırken liste uzar; hedef o anki uzunlukla sınırlanmaz.
    final to = at.pixels + by;
    evReduceMotion(context) ? at.jumpTo(to) : at.animateTo(to, duration: const Duration(milliseconds: 520), curve: Curves.easeInOutCubic);
  }

  @override
  Widget build(BuildContext context) => RegionFigure(
    selected: [if (_on case final r?) r],
    light: _on == null ? MuscleMap.lightOf(widget.sets) : null,
    onTap: _tap,
    plain: (_) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: GlassSpace.page),
      child: MuscleGrid(sets: widget.sets.sets, onTap: (r) => openRegion(context, r)),
    ),
    under: Padding(
      key: _card,
      padding: const EdgeInsets.symmetric(horizontal: GlassSpace.page),
      child: AnimatedSize(
        duration: evReduceMotion(context) ? Duration.zero : const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        child: switch (_on) {
          null => SizedBox(
            width: double.infinity,
            child: Text((widget.sets.sets.isEmpty ? 'ev.progress.mapEmpty' : 'ev.progress.mapHint').tr(), textAlign: TextAlign.center, style: GlassType.soft),
          ),
          final r => _RegionCard(key: ValueKey(r), region: r, book: widget.book, sets: widget.sets),
        },
      ),
    ),
  );
}

/// "9 set": haftalık ortalama; ilk hafta dolmadıysa bu haftanın toplamı.
(String, String) regionSets(BodyRegion r, MuscleSets s) {
  final n = (s.sets[r.group] ?? 0).round();
  return (countText('ev.custom.sets', n), (s.weeks == 0 ? 'ev.progress.setsSoFar' : 'ev.progress.setsPerWeek').tr());
}

class _RegionCard extends StatelessWidget {
  final BodyRegion region;
  final MoveBook book;
  final MuscleSets sets;
  const _RegionCard({super.key, required this.region, required this.book, required this.sets});

  static const _lines = 3;

  @override
  Widget build(BuildContext context) {
    final h = book.region(region);
    final (count, unit) = regionSets(region, sets);
    final lines = [for (final d in h.days) for (final m in d.moves) (d.at, m)].take(_lines).toList();
    final best = h.moves.where((m) => m.improved).firstOrNull;
    return GlassPanel(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: MergeSemantics(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        WordText(region.label, style: GlassType.section),
                        Text(h.days.isEmpty ? 'ev.progress.regionNone'.tr() : 'ev.progress.regionLast'.tr(args: [dayLabel(context, h.days.first.at)]), style: GlassType.soft),
                      ],
                    ),
                  ),
                  if (h.days.isNotEmpty) ...[
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [Text(count, style: GlassType.section.copyWith(color: GlassColors.mintText)), Text(unit, style: GlassType.soft)],
                    ),
                  ],
                ],
              ),
            ),
          ),
          if (best != null) ...[
            Padding(padding: const EdgeInsets.fromLTRB(18, 16, 18, 0), child: Text('ev.progress.heroBest'.tr(), style: GlassType.strong(14).copyWith(color: GlassColors.mintText))),
            MoveRow(move: best),
          ],
          if (lines.isNotEmpty) ...[
            Padding(padding: EdgeInsets.fromLTRB(18, best == null ? 16 : 8, 18, 4), child: Text('ev.progress.regionRecent'.tr(), style: GlassType.strong(14).copyWith(color: GlassColors.mintText))),
            for (final (at, m) in lines) RegionMoveLine(book: book, move: m, at: at),
          ],
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (BodyV2Access.on) GlassButton('ev.progress.trainRegion'.tr(), icon: Icons.play_arrow_rounded, onPressed: () => trainRegion(context, region)),
                if (h.days.isNotEmpty) ...[const SizedBox(height: 4), Center(child: EvTextButton('ev.progress.regionAll'.tr(), onPressed: () => openRegion(context, region)))],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Geçmişteki tek satır: hareket, günü ve setleri ("10 × 12"). Başka bölgenin hareketi bu
/// bölgeye yalnız yardım ettiyse yazar.
class RegionMoveLine extends StatelessWidget {
  final MoveBook book;
  final RegionMove move;

  /// Verilirse gün de yazılır.
  final DateTime? at;
  final bool thumb;
  const RegionMoveLine({super.key, required this.book, required this.move, this.at, this.thumb = false});

  @override
  Widget build(BuildContext context) {
    final e = book.library[move.log.exerciseId]!, p = move.point, trend = book.move(e.id);
    final sub = [if (at != null) dayLabel(context, at!), if (move.helped) 'ev.progress.regionHelped'.tr()].join(' · ');
    final head = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [WordText(e.name.of(evLang(context)), style: GlassType.strong(15).copyWith(height: 1.3)), if (sub.isNotEmpty) Text(sub, style: GlassType.soft)],
    );
    final body =
        p == null
            ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [head, Text(countText('ev.custom.sets', move.log.setsDone), style: GlassType.soft)])
            : SetsLine(leading: head, point: p, change: trend?.versusLast(p));
    return GlassTouch(
      borderRadius: BorderRadius.zero,
      onTap: trend == null ? null : () => openMove(context, e.id),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        child: thumb ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [ExerciseThumb(e, width: 72), const SizedBox(width: 14), Expanded(child: body)]) : body,
      ),
    );
  }
}

/// Bir bölgenin bütün geçmişi: haftalık seti, hareketlerinin gidişi, gün gün setleri ve ağırlıkları.
class RegionScreen extends StatefulWidget {
  final BodyRegion region;

  /// Antrenman sonundan açılınca aynı bölgeyi yeniden çalıştırma düğmesi durmaz.
  final bool train;
  const RegionScreen({super.key, required this.region, this.train = true});

  @override
  State<RegionScreen> createState() => _RegionScreenState();
}

class _RegionScreenState extends State<RegionScreen> {
  int _shown = 8;

  @override
  Widget build(BuildContext context) {
    final book = MoveBook.watch(context), r = widget.region, h = book.region(r), now = DateTime.now(), sets = book.muscleSets(now);
    final locale = context.locale.toString();
    final (count, unit) = regionSets(r, sets);
    Widget page(Widget child, {double top = 0}) => Padding(padding: EdgeInsets.fromLTRB(GlassSpace.page, top, GlassSpace.page, 0), child: child);
    return EvPage(
      title: r.label,
      bottom: widget.train && BodyV2Access.on ? EvButton('ev.progress.trainRegion'.tr(), onPressed: () => trainRegion(context, r)) : null,
      child: ListView(
        padding: const EdgeInsets.only(top: 6, bottom: 32),
        children: [
          if (h.days.isEmpty)
            page(Text('ev.progress.regionNone'.tr(), style: GlassType.body))
          else
            page(
              StatRow([
                (count, unit, null),
                (daysBetween(h.days.first.at, now) > 1 ? evDay(h.days.first.at, locale) : dayLabel(context, h.days.first.at), 'ev.progress.regionLastShort'.tr(), null),
                ('${h.days.length}', countText('ev.progress.sessions', h.days.length), null),
              ]),
            ),
          if (h.moves.isNotEmpty) ...[
            GlassSection('ev.progress.moves'.tr()),
            page(GlassGroup(dividerInset: 96, children: [for (final m in h.moves) MoveRow(key: ValueKey(m.exercise.id), move: m)])),
          ],
          if (h.days.isNotEmpty) GlassSection('ev.progress.regionPast'.tr(), subtitle: h.hasRecord ? 'ev.progress.setsNote'.tr() : null),
          for (final d in h.days.take(_shown)) ...[
            page(Semantics(header: true, child: Text(evDay(d.at, locale), style: GlassType.strong(14).copyWith(color: GlassColors.mintText))), top: 10),
            page(GlassGroup(dividerInset: 18, children: [for (final m in d.moves) RegionMoveLine(book: book, move: m, thumb: true)]), top: 8),
          ],
          if (h.days.length > _shown) page(Center(child: EvTextButton('ev.progress.showOlder'.tr(), onPressed: () => setState(() => _shown += 20))), top: 8),
        ],
      ),
    );
  }
}
