import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../constants/count_text.dart';
import '../../features/body/application/body_state.dart';
import '../../features/body/ui/body_common.dart' show ExerciseThumb;
import '../../features/body/ui/body_labels.dart';
import '../glass/evenly_glass.dart';
import '../widgets/evenly_widgets.dart';
import '../widgets/word_text.dart';
import 'history_screen.dart' show recordTitle, showSessionSheet;
import 'move_progress.dart';

String _duration(SessionRecord r) => r.isMind ? elapsedLabel(r.seconds) : minutesLabel((r.seconds / 60).round().clamp(1, 999));

/// Seansın ayrıntısı: setleri yazılmış antrenmanda hareket hareket sayfa, nefes
/// seansı ve set kaydı olmayan eski antrenmanda kısa pencere.
Future<void> openSession(BuildContext context, SessionRecord r, MoveBook book, {bool showKcal = false}) {
  if (r.isMind || !book.session(r).any((e) => e.$2 != null)) return showSessionSheet(context, r, showKcal: showKcal);
  return Navigator.of(context).push(EvPageRoute(builder: (_) => SessionScreen(record: r, showKcal: showKcal)));
}

/// Son antrenmanlar satırı: adı, günü, süresi ve kırdığı rekor sayısı.
class SessionRow extends StatelessWidget {
  final SessionRecord record;
  final MoveBook book;
  final bool showKcal;
  const SessionRow({super.key, required this.record, required this.book, this.showKcal = false});

  @override
  Widget build(BuildContext context) {
    final r = record, best = r.isMind ? 0 : book.records(r);
    final kcal = showKcal && !r.isMind && (r.kcal ?? 0) > 0;
    void open() => openSession(context, r, book, showKcal: showKcal);
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: GlassTouch(
          borderRadius: BorderRadius.zero,
          onTap: open,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 14, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(recordTitle(r), style: GlassType.strong(15), maxLines: 1, overflow: TextOverflow.ellipsis),
                      Text(
                        [
                          DateFormat.MMMEd(context.locale.toString()).format(r.at),
                          _duration(r),
                          if (kcal) 'ev.energy.kcal'.tr(args: ['${r.kcal}']),
                          if (!r.isMind && !r.full) 'ev.history.partial'.tr(),
                        ].join(' · '),
                        style: GlassType.soft,
                      ),
                      if (best > 0) Text(countText('ev.progress.records', best), style: GlassType.strong(13).copyWith(color: GlassColors.amber)),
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
}

/// Tek antrenman: o gün hangi harekette hangi setler yapıldı.
class SessionScreen extends StatelessWidget {
  final SessionRecord record;
  final bool showKcal;
  const SessionScreen({super.key, required this.record, this.showKcal = false});

  @override
  Widget build(BuildContext context) {
    final book = MoveBook.watch(context), r = record, lang = evLang(context), locale = context.locale.toString();
    final moves = book.session(r), best = book.records(r);
    final sets = moves.fold<int>(0, (n, e) => n + (e.$2?.sets.length ?? e.$1.setsDone));
    Widget page(Widget child, {double top = 0}) => Padding(padding: EdgeInsets.fromLTRB(GlassSpace.page, top, GlassSpace.page, 0), child: child);
    return EvPage(
      title: DateFormat.MMMMEEEEd(locale).format(r.at),
      child: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          page(Text(recordTitle(r), style: GlassType.hero), top: 6),
          if (best > 0) page(Text(countText('ev.progress.sessionRecords', best), style: GlassType.strong(15).copyWith(color: GlassColors.amber)), top: 2),
          page(
            StatRow([
              (_duration(r), 'ev.history.detailDuration'.tr(), null),
              (countText('ev.custom.sets', sets), countText('ev.unit.moves', moves.length), null),
              if (r.effort != null) ('ev.effort.${r.effort!.name}'.tr(), 'ev.history.detailEffort'.tr(), null),
            ]),
            top: 16,
          ),
          for (final (icon, text) in [
            if (showKcal && (r.kcal ?? 0) > 0) (Icons.local_fire_department_outlined, '${'ev.history.detailEnergy'.tr()}: ${'ev.energy.kcal'.tr(args: ['${r.kcal}'])}'),
            if (!r.full) (Icons.timelapse_rounded, 'ev.history.detailPartial'.tr()),
            if (r.camera) (Icons.videocam_outlined, 'ev.history.detailCamera'.tr()),
          ])
            page(
              Row(
                children: [Icon(icon, size: 18, color: GlassColors.amber), const SizedBox(width: 10), Expanded(child: Text(text, style: GlassType.body))],
              ),
              top: 12,
            ),
          page(
            GlassGroup(
              dividerInset: 14,
              children: [
                for (final (log, point) in moves)
                  GlassTouch(
                    borderRadius: BorderRadius.zero,
                    onTap: book.move(log.exerciseId) == null ? null : () => openMove(context, log.exerciseId),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ExerciseThumb(book.library[log.exerciseId]!, width: 72),
                          const SizedBox(width: 14),
                          Expanded(
                            child:
                                point == null
                                    ? Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        WordText(book.library[log.exerciseId]!.name.of(lang), style: GlassType.strong(15)),
                                        Text(countText('ev.custom.sets', log.setsDone), style: GlassType.soft),
                                      ],
                                    )
                                    : SetsLine(
                                      leading: WordText(book.library[log.exerciseId]!.name.of(lang), style: GlassType.strong(15)),
                                      point: point,
                                      change: book.move(log.exerciseId)!.versusLast(point),
                                    ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            top: 22,
          ),
        ],
      ),
    );
  }
}
