import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../models/sleep_entry.dart';
import '../../glass/evenly_glass.dart';
import '../../widgets/ev_sheet.dart';
import '../../widgets/evenly_widgets.dart';
import '../mind_scene.dart' show MindScenes;
import 'dream_journal_screen.dart';
import 'sleep_common.dart';
import 'sleep_insights_screen.dart' show SleepDetailCharts;
import 'sleep_log_screen.dart';
import 'sleep_logic.dart';

/// Uyku: tek sayfada son gece, haftalık özet, (Premium) grafikler ve son
/// kayıtlar. Kayıt yokken yalnız tek bir "kaydet" çağrısı. Rüya günlüğü alttaki
/// ikincil alanda (kayıtları ve hakları değişmedi). Veri SleepProvider'dan.
class SleepCenterScreen extends StatelessWidget {
  const SleepCenterScreen({super.key});

  static const recentCount = 7;

  @override
  Widget build(BuildContext context) {
    final stats = SleepStats(watchSleepEntries(context));
    final latest = stats.latest;
    final recent = stats.sorted.take(recentCount).toList();
    void journal() => Navigator.of(context).push(EvPageRoute(builder: (_) => const DreamJournalScreen()));
    return EvPage(
      title: 'ev.sleep.title'.tr(),
      mood: EvMood.night,
      behindBar: true,
      bottom: EvButton('ev.sleep.log'.tr(), icon: Icons.add_rounded, kind: EvButtonKind.breath, onPressed: () => _log(context)),
      child: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          EvSceneHeader(
            MindScenes.night,
            height: EvSceneHeader.fit(context, share: 0.42),
            textFrom: 0.54,
            child: latest == null ? const _Empty() : _Latest(entry: latest),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: GlassSpace.page),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (latest != null) ...[
                  const SizedBox(height: 28),
                  SleepWeekCard(stats: stats),
                  const SizedBox(height: 28),
                  SleepDetailCharts(stats: stats),
                ],
                const SizedBox(height: 20),
                EvSheetOption(
                  icon: Icons.auto_stories_outlined,
                  title: 'ev.sleep.journal'.tr(),
                  subtitle: 'ev.sleep.journalSub'.tr(),
                  trailing: const Icon(Icons.chevron_right_rounded, color: GlassColors.textSoft, size: 22),
                  onTap: journal,
                ),
                if (latest != null) ...[
                  const SizedBox(height: 20),
                  Semantics(header: true, child: Text('ev.sleep.recent'.tr(), style: GlassType.section)),
                  const SizedBox(height: 4),
                  for (final e in recent) SleepEntryTile(entry: e, onTap: () => _log(context, existing: e)),
                ],
                const SizedBox(height: 14),
                Text('ev.sleep.dayRule'.tr(), style: GlassType.soft),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static void _log(BuildContext context, {SleepEntry? existing}) =>
      Navigator.of(context).push(EvPageRoute(builder: (_) => SleepLogScreen(existing: existing)));
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('ev.sleep.empty'.tr(), style: GlassType.hero),
      const SizedBox(height: 6),
      Text('ev.sleep.emptySub'.tr(), style: GlassType.body.copyWith(fontSize: 16)),
    ],
  );
}

/// Son gece: sayfanın ana bilgisi.
class _Latest extends StatelessWidget {
  final SleepEntry entry;
  const _Latest({required this.entry});

  @override
  Widget build(BuildContext context) {
    final d = entry.actualSleep;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('${'ev.sleep.latest'.tr()} · ${dayLabel(context, entry.date)}', style: GlassType.strong(15).copyWith(color: GlassColors.amber)),
        FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(formatHm(d), style: GlassType.strong(42))),
        Text('ev.sleep.duration'.tr(), style: GlassType.soft),
        const SizedBox(height: 10),
        Text('${clockText(entry.bedTime)} – ${clockText(entry.wakeTime)} · ${balanceText(entry.sleepDebt)}', style: GlassType.strong(15)),
        const SizedBox(height: 4),
        Text(SleepInput.verdictKey(d).tr(), style: GlassType.body),
      ],
    );
  }
}
