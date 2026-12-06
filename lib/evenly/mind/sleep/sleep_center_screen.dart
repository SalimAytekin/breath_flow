import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../models/sleep_entry.dart';
import '../../theme/evenly_theme.dart';
import '../../widgets/evenly_widgets.dart';
import 'dream_journal_screen.dart';
import 'sleep_common.dart';
import 'sleep_insights_screen.dart';
import 'sleep_log_screen.dart';
import 'sleep_logic.dart';

/// Uyku merkezi: son gece, bu haftanın özeti, analiz ve rüya günlüğü, son kayıtlar.
/// Eski `lib/screens/sleep_hub_screen.dart` yerine. Veri SleepProvider'dan.
class SleepCenterScreen extends StatelessWidget {
  const SleepCenterScreen({super.key});

  static const recentCount = 5;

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
          if (latest == null) const _EmptyCard() else _LatestCard(entry: latest),
          const SizedBox(height: 16),
          SleepWeekCard(stats: stats),
          const SizedBox(height: 16),
          _LinkCard(
            icon: Icons.insights_rounded,
            title: 'ev.sleep.insights'.tr(),
            subtitle: 'ev.sleep.insightsSub'.tr(),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SleepInsightsScreen())),
          ),
          const SizedBox(height: 12),
          _LinkCard(
            icon: Icons.auto_stories_outlined,
            title: 'ev.sleep.journal'.tr(),
            subtitle: 'ev.sleep.journalSub'.tr(),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const DreamJournalScreen())),
          ),
          if (recent.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text('ev.sleep.recent'.tr(), style: EvenlyText.heading),
            const SizedBox(height: 10),
            for (final e in recent) SleepEntryTile(entry: e, onTap: () => _log(context, existing: e)),
          ],
        ],
      ),
    );
  }

  static void _log(BuildContext context, {SleepEntry? existing}) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => SleepLogScreen(existing: existing)));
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
            '${'ev.sleep.latest'.tr().toUpperCase()} · ${dayLabel(context, entry.date).toUpperCase()}',
            style: EvenlyText.overline.copyWith(color: EvenlyColors.breath),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(formatHm(d), style: EvenlyText.display)),
          const SizedBox(height: 4),
          EvMeta(Icons.schedule_rounded, '${clockText(entry.bedTime)} – ${clockText(entry.wakeTime)} · ${balanceText(entry.sleepDebt)}'),
          const SizedBox(height: 10),
          Text(SleepInput.verdictKey(d).tr(), style: EvenlyText.body),
        ],
      ),
    );
  }
}

class _LinkCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const _LinkCard({required this.icon, required this.title, required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) => EvCard(
    onTap: onTap,
    child: Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(color: EvenlyColors.breath.withValues(alpha: 0.14), shape: BoxShape.circle),
          child: Icon(icon, color: EvenlyColors.breath, size: 22),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [Text(title, style: EvenlyText.subheading), const SizedBox(height: 2), Text(subtitle, style: EvenlyText.small)],
          ),
        ),
        const Icon(Icons.arrow_forward_rounded, color: EvenlyColors.breath),
      ],
    ),
  );
}
