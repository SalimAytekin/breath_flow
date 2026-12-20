import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/body/application/body_state.dart';
import '../../features/body/data/body_content.dart';
import '../../features/body/ui/body_labels.dart';
import '../../features/coach/application/coach_history.dart';
import '../access/evenly_access.dart';
import '../theme/evenly_theme.dart';
import '../widgets/evenly_widgets.dart';

/// Geçmiş türü filtresi.
enum HistoryKind { all, workout, breath, camera }

/// Kayıt türü filtresine uyuyor mu (saf; testlerde kullanılır).
bool historyMatches(SessionRecord r, HistoryKind k) => switch (k) {
      HistoryKind.all => true,
      HistoryKind.workout => !r.isMind,
      HistoryKind.breath => r.isMind,
      HistoryKind.camera => !r.isMind && r.camera,
    };

/// Filtrelenmiş geçmiş: tür, ay ve (seçiliyse) gün. Sınır yok (ana sayfadaki
/// 3 kayıt sınırı burada uygulanmaz).
List<SessionRecord> filterHistory(Iterable<SessionRecord> all, {HistoryKind kind = HistoryKind.all, DateTime? month, DateTime? day}) => [
      for (final r in all)
        if (historyMatches(r, kind) &&
            (month == null || (r.at.year == month.year && r.at.month == month.month)) &&
            (day == null || (r.at.year == day.year && r.at.month == day.month && r.at.day == day.day)))
          r,
    ];

/// Seans geçmişi: ay takvimi (antrenman ve nefes ayrı işaretli), tür ve tarih
/// filtreleri, antrenman / nefes / kamera kayıtları. Eski kayıtlar olduğu gibi okunur.
class HistoryScreen extends StatefulWidget {
  final HistoryKind initialKind;
  const HistoryScreen({super.key, this.initialKind = HistoryKind.all});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late HistoryKind _kind = widget.initialKind;
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime? _day;

  void _shiftMonth(int d) => setState(() {
        _month = DateTime(_month.year, _month.month + d);
        _day = null;
      });

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<BodyProgress>();
    final locale = context.locale.toString();
    final premium = context.watch<EvenlyAccess>().isPremium;
    final list = filterHistory(progress.history, kind: _kind, month: _month, day: _day);
    final now = DateTime.now();
    final isCurrent = _month.year == now.year && _month.month == now.month;
    return EvPage(
      title: 'ev.progress.history'.tr(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 4, EvenlySpace.page, 32),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final k in HistoryKind.values)
                EvChip('ev.history.${k.name}'.tr(),
                    selected: _kind == k,
                    accent: k == HistoryKind.breath ? EvenlyColors.breath : (k == HistoryKind.camera ? EvenlyColors.coach : EvenlyColors.move),
                    onTap: () => setState(() => _kind = k)),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              IconButton(
                tooltip: 'ev.history.prevMonth'.tr(),
                onPressed: () => _shiftMonth(-1),
                icon: const Icon(Icons.chevron_left_rounded, color: EvenlyColors.text),
              ),
              Expanded(child: Text(DateFormat('MMMM y', locale).format(_month), style: EvenlyText.subheading, textAlign: TextAlign.center)),
              IconButton(
                tooltip: 'ev.history.nextMonth'.tr(),
                onPressed: isCurrent ? null : () => _shiftMonth(1),
                icon: Icon(Icons.chevron_right_rounded, color: isCurrent ? EvenlyColors.textFaint : EvenlyColors.text),
              ),
            ],
          ),
          HistoryCalendar(
            progress: progress,
            month: _month,
            locale: locale,
            selected: _day,
            onDay: (d) => setState(() => _day = _day == d ? null : d),
          ),
          const SizedBox(height: 8),
          const _Legend(),
          const SizedBox(height: 16),
          if (_day != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(children: [
                Expanded(child: Text(DateFormat('d MMMM EEEE', locale).format(_day!), style: EvenlyText.bodyStrong)),
                TextButton(onPressed: () => setState(() => _day = null), child: Text('ev.history.wholeMonth'.tr())),
              ]),
            ),
          if (list.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text('ev.history.none'.tr(), style: EvenlyText.caption, textAlign: TextAlign.center),
            )
          else
            EvCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Column(children: [for (final r in list) HistoryRow(record: r, locale: locale, showKcal: premium || progress.kcalFreeFor(r))]),
            ),
          if (_kind == HistoryKind.camera || _kind == HistoryKind.all) _CoachResults(month: _month, day: _day),
        ],
      ),
    );
  }
}

/// Tek kayıt satırı: tarih, başlık, gerçek süre ve tür etiketi.
class HistoryRow extends StatelessWidget {
  final SessionRecord record;
  final String locale;
  final bool showKcal;
  const HistoryRow({super.key, required this.record, required this.locale, this.showKcal = false});

  @override
  Widget build(BuildContext context) {
    final r = record;
    final duration = r.isMind ? elapsedLabel(r.seconds) : minutesLabel((r.seconds / 60).round().clamp(1, 999));
    final kcal = !r.isMind && showKcal && r.kcal != null && r.kcal! > 0 ? ' · ${'ev.energy.kcal'.tr(args: ['${r.kcal}'])}' : '';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: r.isMind ? EvenlyColors.breath.withValues(alpha: 0.16) : EvenlyColors.surfaceHigh,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(r.isMind ? Icons.spa_rounded : Icons.fitness_center_rounded, color: r.isMind ? EvenlyColors.breath : EvenlyColors.move, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(r.title, style: EvenlyText.bodyStrong, maxLines: 1, overflow: TextOverflow.ellipsis),
                Text('${DateFormat('d MMM, HH:mm', locale).format(r.at)} · $duration$kcal', style: EvenlyText.small),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Wrap(spacing: 4, runSpacing: 4, alignment: WrapAlignment.end, children: [
            if (r.isMind) EvTag('ev.mind.tag'.tr(), color: EvenlyColors.breath),
            if (r.camera) EvTag('ev.history.camera'.tr(), color: EvenlyColors.coach),
            if (!r.isMind && !r.full) EvTag('ev.history.partial'.tr(), color: EvenlyColors.textMuted),
          ]),
        ],
      ),
    );
  }
}

/// Ay takvimi: antrenman günleri dolu daire, nefes günleri halka; ikisi birden
/// dolu daire + nefes noktası. Bugün çerçeveli; seçili gün vurgulu.
class HistoryCalendar extends StatelessWidget {
  final BodyProgress progress;
  final DateTime month;
  final String locale;
  final DateTime? selected;
  final ValueChanged<DateTime>? onDay;
  const HistoryCalendar({super.key, required this.progress, required this.month, required this.locale, this.selected, this.onDay});

  @override
  Widget build(BuildContext context) {
    final first = DateTime(month.year, month.month, 1);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final offset = first.weekday - 1;
    final weekStart = BodyProgress.weekStart(first);
    final now = DateTime.now();
    return EvCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Center(
                    child: Text(
                      DateFormat('E', locale).format(weekStart.add(Duration(days: i))).characters.take(2).toString(),
                      style: EvenlyText.small.copyWith(color: EvenlyColors.textFaint),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, mainAxisSpacing: 6, crossAxisSpacing: 6),
            itemCount: offset + daysInMonth,
            itemBuilder: (_, i) {
              if (i < offset) return const SizedBox.shrink();
              final day = DateTime(month.year, month.month, i - offset + 1);
              final (body, mind) = progress.dayKinds(day);
              final today = day.year == now.year && day.month == now.month && day.day == now.day;
              final sel = selected != null && selected!.year == day.year && selected!.month == day.month && selected!.day == day.day;
              final label = [
                DateFormat('d MMMM', locale).format(day),
                if (body) 'ev.history.workout'.tr(),
                if (mind) 'ev.history.breath'.tr(),
              ].join(', ');
              return Semantics(
                button: onDay != null,
                selected: sel,
                label: label,
                excludeSemantics: true,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onDay == null ? null : () => onDay!(day),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: body ? EvenlyColors.move : (sel ? EvenlyColors.surfaceHigh : Colors.transparent),
                          border: !body && mind
                              ? Border.all(color: EvenlyColors.breath, width: 2)
                              : (today || sel ? Border.all(color: sel ? EvenlyColors.text : EvenlyColors.move, width: 1.5) : null),
                        ),
                        child: Text('${day.day}', style: EvenlyText.small.copyWith(color: body ? EvenlyColors.onMove : EvenlyColors.textBody)),
                      ),
                      if (body && mind)
                        Positioned(
                          bottom: 2,
                          child: Container(width: 6, height: 6, decoration: const BoxDecoration(color: EvenlyColors.breath, shape: BoxShape.circle)),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    Widget dot(Color fill, {Color? ring}) => Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(shape: BoxShape.circle, color: fill, border: ring == null ? null : Border.all(color: ring, width: 2)),
        );
    return Wrap(spacing: 16, runSpacing: 6, children: [
      Row(mainAxisSize: MainAxisSize.min, children: [dot(EvenlyColors.move), const SizedBox(width: 6), Text('ev.history.workout'.tr(), style: EvenlyText.small)]),
      Row(mainAxisSize: MainAxisSize.min, children: [
        dot(Colors.transparent, ring: EvenlyColors.breath),
        const SizedBox(width: 6),
        Text('ev.history.breath'.tr(), style: EvenlyText.small),
      ]),
    ]);
  }
}

/// Kamera sonuçları (CoachHistory): yalnız kameranın saydığı tekrarlar.
class _CoachResults extends StatelessWidget {
  final DateTime month;
  final DateTime? day;
  const _CoachResults({required this.month, this.day});

  @override
  Widget build(BuildContext context) {
    CoachHistory? h;
    try {
      h = context.watch<CoachHistory>();
    } on ProviderNotFoundException {
      h = null;
    }
    final records = [
      for (final r in h?.records ?? const <CoachSessionRecord>[])
        if (r.at.year == month.year && r.at.month == month.month && (day == null || r.at.day == day!.day)) r,
    ];
    if (records.isEmpty) return const SizedBox.shrink();
    final content = context.watch<BodyContent>();
    final locale = context.locale.toString();
    final lang = context.locale.languageCode;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 20),
        Text('ev.progress.coachHistory'.tr(), style: EvenlyText.heading),
        const SizedBox(height: 10),
        EvCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Column(
            children: [
              for (final r in records)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      const Icon(Icons.videocam_outlined, color: EvenlyColors.coach, size: 22),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(content.exercise(r.exerciseId)?.name.of(lang) ?? r.exerciseId,
                                style: EvenlyText.bodyStrong, maxLines: 1, overflow: TextOverflow.ellipsis),
                            Text(
                              '${DateFormat('d MMM, HH:mm', locale).format(r.at)} · ${r.reps} ${'ev.live.reps'.tr().toLowerCase()} (${'ev.source.${r.source.name}'.tr()})',
                              style: EvenlyText.small,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
