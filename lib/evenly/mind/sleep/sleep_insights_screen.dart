import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/calendar.dart';
import '../../../features/body/ui/body_common.dart' show showEvenlyPremium;
import '../../../models/sleep_entry.dart';
import '../../access/evenly_access.dart';
import '../../glass/evenly_glass.dart';
import '../../widgets/ev_sheet.dart';
import 'sleep_common.dart';
import 'sleep_center_screen.dart';
import 'sleep_logic.dart';

/// Uyku detay grafikleri: Premium'da haftalık grafik ve aylık özet, değilse
/// kilit kartı (mevcut Premium sınırı korunur). Uyku merkezinde gösterilir.
class SleepDetailCharts extends StatelessWidget {
  final SleepStats stats;
  const SleepDetailCharts({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    final premium = context.watch<EvenlyAccess>().isPremium;
    if (!premium) return const _LockedCard();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [_WeekChart(stats: stats), const SizedBox(height: 28), _MonthCard(stats: stats)],
    );
  }
}

/// Eski "Uyku analizi" sayfası. Özet ve analiz tek sayfada birleşti (UX V2 §6);
/// eski bağlantılar için aynı içeriği gösteren uyku merkezine yönlendirir.
class SleepInsightsScreen extends StatelessWidget {
  const SleepInsightsScreen({super.key});

  @override
  Widget build(BuildContext context) => const SleepCenterScreen();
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('ev.sleep.weekChart'.tr(), style: GlassType.section),
        const SizedBox(height: 4),
        Text('ev.sleep.target'.tr(), style: GlassType.soft),
        const SizedBox(height: 18),
        SizedBox(
          height: _barArea,
          child: Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                bottom: _barArea * SleepEntry.standardTargetHours / _maxHours,
                child: Container(height: 1, color: GlassColors.amber.withValues(alpha: 0.5)),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [for (var i = 0; i < 7; i++) Expanded(child: _bar(stats.on(addDays(start, i))))],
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
                  DateFormat('E', locale).format(addDays(start, i)).characters.take(2).toString(),
                  style: GlassType.soft,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                ),
              ),
          ],
        ),
      ],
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
          color: h == 0 ? const Color(0x33EDF5EF) : (good ? GlassColors.amber : GlassColors.amber.withValues(alpha: 0.5)),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('ev.sleep.month'.tr(), style: GlassType.section),
        const SizedBox(height: 14),
        if (s.monthNights == 0)
          Text('ev.sleep.noData'.tr(), style: GlassType.body)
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
    );
  }
}

class _LockedCard extends StatelessWidget {
  const _LockedCard();

  @override
  Widget build(BuildContext context) => EvSheetOption(
    icon: Icons.lock_outline_rounded,
    title: 'ev.sleep.locked'.tr(),
    subtitle: 'ev.sleep.unlock'.tr(),
    trailing: const Icon(Icons.chevron_right_rounded, color: GlassColors.textSoft, size: 22),
    onTap: () => showEvenlyPremium(context, source: 'sleep_insights'),
  );
}
