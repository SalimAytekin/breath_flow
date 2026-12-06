import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/journal_entry.dart';
import '../../../models/sleep_entry.dart';
import '../../../providers/journal_provider.dart';
import '../../../providers/sleep_provider.dart';
import '../../theme/evenly_theme.dart';
import '../../widgets/evenly_widgets.dart';
import 'sleep_logic.dart';

/// Uyku kayıtları (dinleyerek). Kaynak SleepProvider; o yoksa (önizleme/test)
/// ağaçta verilmiş bir `List<SleepEntry>`; o da yoksa boş liste.
List<SleepEntry> watchSleepEntries(BuildContext context) {
  try {
    return context.watch<SleepProvider>().sleepEntries;
  } on ProviderNotFoundException {
    try {
      return context.watch<List<SleepEntry>>();
    } on ProviderNotFoundException {
      return const [];
    }
  }
}

SleepProvider? maybeSleep(BuildContext context) {
  try {
    return context.read<SleepProvider>();
  } on ProviderNotFoundException {
    return null;
  }
}

JournalProvider? maybeJournal(BuildContext context) {
  try {
    return context.read<JournalProvider>();
  } on ProviderNotFoundException {
    return null;
  }
}

/// Rüya günlüğü kayıtları. Kaynak JournalProvider; o yoksa (önizleme/test)
/// ağaçta verilmiş bir `List<JournalEntry>`; o da yoksa boş liste.
List<JournalEntry> watchJournalEntries(BuildContext context, {bool listen = true}) {
  try {
    return listen ? context.watch<JournalProvider>().entries : context.read<JournalProvider>().entries;
  } on ProviderNotFoundException {
    try {
      return listen ? context.watch<List<JournalEntry>>() : context.read<List<JournalEntry>>();
    } on ProviderNotFoundException {
      return const [];
    }
  }
}

/// "7 sa 20 dk" / "45 dk".
String formatHm(Duration d) {
  final m = d.inMinutes.abs();
  if (m < 60) return 'ev.mind.minutes'.tr(args: ['$m']);
  return 'ev.sleep.hm'.tr(args: ['${m ~/ 60}', '${m % 60}']);
}

/// Hedefe göre fark: "1 sa 10 dk eksik" / "20 dk fazla" / "Hedefte".
String balanceText(Duration d) {
  if (d.inMinutes == 0) return 'ev.sleep.onTarget'.tr();
  return (d.isNegative ? 'ev.sleep.deficit' : 'ev.sleep.surplus').tr(args: [formatHm(d)]);
}

/// "Bugün", "Dün" ya da "Pzt 3 Ara".
String dayLabel(BuildContext context, DateTime d, {DateTime? now}) {
  final n = now ?? DateTime.now();
  if (SleepStats.sameDay(d, n)) return 'ev.sleep.today'.tr();
  if (SleepStats.sameDay(d, n.subtract(const Duration(days: 1)))) return 'ev.sleep.yesterday'.tr();
  return DateFormat('EEE d MMM', context.locale.languageCode).format(d);
}

String clockText(DateTime t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

/// Değer + etiket kutusu (özet kartlarında yan yana).
class SleepStat extends StatelessWidget {
  final String value;
  final String label;
  final Color? color;
  const SleepStat(this.value, this.label, {super.key, this.color});

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(value, style: EvenlyText.number.copyWith(color: color), maxLines: 1),
        ),
        const SizedBox(height: 2),
        Text(label, style: EvenlyText.small, maxLines: 2, overflow: TextOverflow.ellipsis),
      ],
    ),
  );
}

/// Bu haftanın özeti: ortalama, kayıtlı gece, hedefe göre fark, puan.
class SleepWeekCard extends StatelessWidget {
  final SleepStats stats;
  const SleepWeekCard({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    final s = stats;
    final balance = s.weekBalance;
    return EvCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('ev.sleep.thisWeek'.tr(), style: EvenlyText.heading),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SleepStat(s.weekNights == 0 ? '–' : formatHm(s.weekAverage), 'ev.sleep.avg'.tr()),
              const SizedBox(width: 12),
              SleepStat('${s.weekNights}', 'ev.sleep.nights'.tr()),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SleepStat(
                s.weekNights == 0 ? '–' : balanceText(balance),
                'ev.sleep.balance'.tr(),
                color: s.weekNights == 0 ? null : (balance.isNegative ? EvenlyColors.danger : EvenlyColors.move),
              ),
              const SizedBox(width: 12),
              SleepStat(s.weekNights == 0 ? '–' : '${s.weekScore}', 'ev.sleep.score'.tr()),
            ],
          ),
          const SizedBox(height: 10),
          Text('${'ev.sleep.target'.tr()} · ${'ev.sleep.scoreHint'.tr()}', style: EvenlyText.small),
        ],
      ),
    );
  }
}

/// Bir uyku kaydı satırı: gün, saatler, süre.
class SleepEntryTile extends StatelessWidget {
  final SleepEntry entry;
  final VoidCallback? onTap;
  const SleepEntryTile({super.key, required this.entry, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: EvCard(
        onTap: onTap,
        radius: EvenlySpace.radiusTile,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            const Icon(Icons.nightlight_round, color: EvenlyColors.breath, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(dayLabel(context, entry.date), style: EvenlyText.bodyStrong, maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text('${clockText(entry.bedTime)} – ${clockText(entry.wakeTime)}', style: EvenlyText.small),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(formatHm(entry.actualSleep), style: EvenlyText.bodyStrong.copyWith(color: EvenlyColors.breath)),
          ],
        ),
      ),
    );
  }
}
