import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../features/body/ui/body_common.dart' show showEvenlyPremium;
import '../../../models/sleep_entry.dart';
import '../../access/evenly_access.dart';
import '../../theme/evenly_theme.dart';
import '../../widgets/evenly_widgets.dart';
import 'sleep_common.dart';
import 'sleep_log_screen.dart';
import 'sleep_logic.dart';

/// Uyku analizi. Eski `sleep_analytics_screen.dart` ile aynı ayrım
/// (`PremiumProvider.featureSleepAnalytics`): haftalık özet ve son kayıtlar herkese açık;
/// haftalık grafik ve aylık özet premium. Yetki [EvenlyAccess]'ten okunur
/// (PremiumProvider'dan beslenir).
class SleepInsightsScreen extends StatelessWidget {
  const SleepInsightsScreen({super.key});

  static const recentCount = 7;

  @override
  Widget build(BuildContext context) {
    final stats = SleepStats(watchSleepEntries(context));
    final premium = context.watch<EvenlyAccess>().isPremium;
    final recent = stats.sorted.take(recentCount).toList();
    return EvPage(
      title: 'ev.sleep.insights'.tr(),
      glow: EvenlyColors.breath,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 8, EvenlySpace.page, 32),
        children: [
          SleepWeekCard(stats: stats),
          const SizedBox(height: 16),
          if (premium) ...[_WeekChart(stats: stats), const SizedBox(height: 16), _MonthCard(stats: stats)] else const _LockedCard(),
          const SizedBox(height: 24),
          Text('ev.sleep.recent'.tr(), style: EvenlyText.heading),
          const SizedBox(height: 10),
          if (recent.isEmpty)
            Text('ev.sleep.noData'.tr(), style: EvenlyText.body)
          else
            for (final e in recent)
              SleepEntryTile(
                entry: e,
                onTap: () => Navigator.of(context).push(EvPageRoute(builder: (_) => SleepLogScreen(existing: e))),
              ),
        ],
      ),
    );
  }
}

/// Pazartesi–Pazar sütunları; çizgi 8 sa hedefi.
class _WeekChart extends StatelessWidget {
  final SleepStats stats;
  const _WeekChart({required this.stats});

  static const _maxHours = 10.0;
  static const _barArea = 120.0;

  @override
  Widget build(BuildContext context) {
    final locale = context.locale.languageCode;
    final start = stats.weekStart;
    return EvCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('ev.sleep.weekChart'.tr(), style: EvenlyText.heading),
          const SizedBox(height: 4),
          Text('ev.sleep.target'.tr(), style: EvenlyText.small),
          const SizedBox(height: 14),
          SizedBox(
            height: _barArea,
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: _barArea * SleepEntry.standardTargetHours / _maxHours,
                  child: Container(height: 1, color: EvenlyColors.breath.withValues(alpha: 0.5)),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [for (var i = 0; i < 7; i++) Expanded(child: _bar(stats.on(start.add(Duration(days: i)))))],
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Text(
                    DateFormat('E', locale).format(start.add(Duration(days: i))).characters.take(2).toString(),
                    style: EvenlyText.small,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _bar(SleepEntry? e) {
    final h = e == null ? 0.0 : (e.actualSleep.inMinutes / 60.0).clamp(0.0, _maxHours);
    final good = e != null && SleepInput.verdictKey(e.actualSleep) == 'ev.sleep.verdictGood';
    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        width: 18,
        height: h == 0 ? 4 : _barArea * h / _maxHours,
        decoration: BoxDecoration(
          color: h == 0 ? EvenlyColors.line : (good ? EvenlyColors.breath : EvenlyColors.breath.withValues(alpha: 0.5)),
          borderRadius: BorderRadius.circular(6),
        ),
      ),
    );
  }
}

class _MonthCard extends StatelessWidget {
  final SleepStats stats;
  const _MonthCard({required this.stats});

  @override
  Widget build(BuildContext context) {
    final s = stats;
    final longest = s.monthLongest;
    final shortest = s.monthShortest;
    return EvCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('ev.sleep.month'.tr(), style: EvenlyText.heading),
          const SizedBox(height: 14),
          if (s.monthNights == 0)
            Text('ev.sleep.noData'.tr(), style: EvenlyText.body)
          else ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SleepStat(formatHm(s.monthAverage), 'ev.sleep.avg'.tr()),
                const SizedBox(width: 12),
                SleepStat('${s.monthNights}', 'ev.sleep.nights'.tr()),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SleepStat(formatHm(longest!.actualSleep), '${'ev.sleep.longest'.tr()} · ${dayLabel(context, longest.date)}'),
                const SizedBox(width: 12),
                SleepStat(formatHm(shortest!.actualSleep), '${'ev.sleep.shortest'.tr()} · ${dayLabel(context, shortest.date)}'),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _LockedCard extends StatelessWidget {
  const _LockedCard();

  @override
  Widget build(BuildContext context) => EvCard(
    color: EvenlyColors.surfaceBreath,
    borderColor: EvenlyColors.breath.withValues(alpha: 0.22),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.lock_outline_rounded, color: EvenlyColors.breath),
        const SizedBox(height: 10),
        Text('ev.sleep.locked'.tr(), style: EvenlyText.body),
        const SizedBox(height: 14),
        EvButton('ev.sleep.unlock'.tr(), kind: EvButtonKind.breath, onPressed: () => showEvenlyPremium(context, source: 'sleep_insights')),
      ],
    ),
  );
}
