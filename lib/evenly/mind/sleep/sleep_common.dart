import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/calendar.dart';
import '../../../models/journal_entry.dart';
import '../../../models/sleep_entry.dart';
import '../../../providers/journal_provider.dart';
import '../../../providers/sleep_provider.dart';
import '../../glass/evenly_glass.dart';
import 'sleep_logic.dart';
import 'package:breathe_flow/evenly/widgets/word_text.dart';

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
  if (SleepStats.sameDay(d, addDays(n, -1))) return 'ev.sleep.yesterday'.tr();
  return DateFormat.MMMEd(context.locale.languageCode).format(d);
}

String clockText(DateTime t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

/// Değer ve etiketi; özetlerde yan yana.
class SleepStat extends StatelessWidget {
  final String value;
  final String label;
  const SleepStat(this.value, this.label, {super.key});

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(value, style: GlassType.strong(22), maxLines: 1)),
        Text(label, style: GlassType.soft),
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
    final none = s.weekNights == 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(header: true, child: Text('ev.sleep.thisWeek'.tr(), style: GlassType.section)),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SleepStat(none ? '–' : formatHm(s.weekAverage), 'ev.sleep.avg'.tr()),
            const SizedBox(width: 16),
            SleepStat('${s.weekNights}', 'ev.sleep.nights'.tr()),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SleepStat(none ? '–' : balanceText(s.weekBalance), 'ev.sleep.balance'.tr()),
            const SizedBox(width: 16),
            SleepStat(none ? '–' : '${s.weekScore}', 'ev.sleep.score'.tr()),
          ],
        ),
        const SizedBox(height: 10),
        Text('${'ev.sleep.target'.tr()} · ${'ev.sleep.scoreHint'.tr()}', style: GlassType.soft),
      ],
    );
  }
}

/// Bir uyku kaydı satırı: gün, saatler, süre.
class SleepEntryTile extends StatelessWidget {
  final SleepEntry entry;
  final VoidCallback? onTap;
  const SleepEntryTile({super.key, required this.entry, this.onTap});

  @override
  Widget build(BuildContext context) => GlassTouch(
    borderRadius: BorderRadius.circular(14),
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                WordText(dayLabel(context, entry.date), style: GlassType.strong(16)),
                Text('${clockText(entry.bedTime)} – ${clockText(entry.wakeTime)}', style: GlassType.soft),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(formatHm(entry.actualSleep), style: GlassType.strong(16)),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right_rounded, color: GlassColors.textSoft, size: 20),
        ],
      ),
    ),
  );
}
