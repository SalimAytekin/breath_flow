import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../models/sleep_entry.dart';
import '../../theme/evenly_theme.dart';
import '../../widgets/evenly_widgets.dart';
import 'dream_journal_screen.dart';
import 'sleep_common.dart';
import 'sleep_insights_screen.dart' show SleepDetailCharts;
import 'sleep_log_screen.dart';
import 'sleep_logic.dart';
import 'package:breathe_flow/utils/locale_case.dart';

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
    return EvPage(
      title: 'ev.sleep.title'.tr(),
      glow: EvenlyColors.breath,
      bottom: EvButton('ev.sleep.log'.tr(), icon: Icons.add_rounded, kind: EvButtonKind.breath, onPressed: () => _log(context)),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 8, EvenlySpace.page, 32),
        children: [
          if (latest == null)
            const _EmptyCard()
          else ...[
            _LatestCard(entry: latest),
            const SizedBox(height: 16),
            SleepWeekCard(stats: stats),
            const SizedBox(height: 16),
            SleepDetailCharts(stats: stats),
            const SizedBox(height: 24),
            Text('ev.sleep.recent'.tr(), style: EvenlyText.heading),
            const SizedBox(height: 10),
            for (final e in recent) SleepEntryTile(entry: e, onTap: () => _log(context, existing: e)),
          ],
          const SizedBox(height: 16),
          Text('ev.sleep.dayRule'.tr(), style: EvenlyText.small),
          const SizedBox(height: 16),
          // İkincil alan: rüya günlüğü.
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.auto_stories_outlined, color: EvenlyColors.breath),
            title: Text('ev.sleep.journal'.tr(), style: EvenlyText.bodyStrong),
            subtitle: Text('ev.sleep.journalSub'.tr(), style: EvenlyText.small),
            trailing: const Icon(Icons.chevron_right_rounded, color: EvenlyColors.textMuted),
            onTap: () => Navigator.of(context).push(EvPageRoute(builder: (_) => const DreamJournalScreen())),
          ),
        ],
      ),
    );
  }

  static void _log(BuildContext context, {SleepEntry? existing}) =>
      Navigator.of(context).push(EvPageRoute(builder: (_) => SleepLogScreen(existing: existing)));
}

class _EmptyCard extends StatelessWidget {
  const _EmptyCard();

  @override
  Widget build(BuildContext context) => EvCard(
    color: EvenlyColors.surfaceBreath,
    borderColor: EvenlyColors.breath.withValues(alpha: 0.22),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.bedtime_outlined, color: EvenlyColors.breath, size: 30),
        const SizedBox(height: 10),
        Text('ev.sleep.empty'.tr(), style: EvenlyText.heading),
        const SizedBox(height: 4),
        Text('ev.sleep.emptySub'.tr(), style: EvenlyText.body),
      ],
    ),
  );
}

class _LatestCard extends StatelessWidget {
  final SleepEntry entry;
  const _LatestCard({required this.entry});

  @override
  Widget build(BuildContext context) {
    final d = entry.actualSleep;
    return EvCard(
      color: EvenlyColors.surfaceBreath,
      borderColor: EvenlyColors.breath.withValues(alpha: 0.22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${'ev.sleep.latest'.tr().upperIn(context)} · ${dayLabel(context, entry.date).upperIn(context)}',
            style: EvenlyText.overline.copyWith(color: EvenlyColors.breath),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(formatHm(d), style: EvenlyText.display)),
          Text('ev.sleep.duration'.tr(), style: EvenlyText.small),
          const SizedBox(height: 4),
          EvMeta(Icons.schedule_rounded, '${clockText(entry.bedTime)} – ${clockText(entry.wakeTime)} · ${balanceText(entry.sleepDebt)}'),
          const SizedBox(height: 10),
          Text(SleepInput.verdictKey(d).tr(), style: EvenlyText.body),
        ],
      ),
    );
  }
}
