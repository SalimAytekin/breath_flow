import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constants/count_text.dart';
import '../../core/calendar.dart';
import '../../features/body/application/body_state.dart';
import '../../features/body/data/body_content.dart';
import '../../features/body/ui/body_common.dart' show EnergyNote, KcalLockedNote;
import '../../features/body/ui/body_labels.dart';
import '../../features/coach/application/coach_history.dart';
import '../access/evenly_access.dart';
import '../glass/evenly_glass.dart';
import '../mind/mind_catalog.dart';
import '../theme/evenly_theme.dart';
import '../widgets/ev_sheet.dart';
import '../widgets/evenly_widgets.dart';
import 'move_progress.dart' show MoveBook;
import 'session_detail.dart' show openSession;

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
    final filtered = _kind != HistoryKind.all || _day != null;
    final book = MoveBook.of(progress, context.watch<BodyContent>().exercises);
    // Haftalık enerji bu ayın görünümünde durur; değer yalnız üyeye üretilir.
    final energy = isCurrent && !filtered && progress.bodyHistory.any((r) => (r.kcal ?? 0) > 0);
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
              Expanded(child: Text(DateFormat.yMMMM(locale).format(_month), style: GlassType.section, textAlign: TextAlign.center)),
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
          if (energy) ...[_Energy(kcal: premium ? progress.kcalInWeek(now) : null), const SizedBox(height: 12)],
          if (_day != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(children: [
                Expanded(child: Text(DateFormat.MMMMEEEEd(locale).format(_day!), style: GlassType.section)),
                EvTextButton('ev.history.wholeMonth'.tr(), onPressed: () => setState(() => _day = null)),
              ]),
            ),
          if (list.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Column(
                children: [
                  Text((filtered ? 'ev.history.none' : 'ev.history.noneYet').tr(), style: GlassType.body, textAlign: TextAlign.center),
                  if (filtered) ...[
                    const SizedBox(height: 6),
                    EvTextButton(
                      'ev.history.showAll'.tr(),
                      onPressed: () => setState(() {
                        _kind = HistoryKind.all;
                        _day = null;
                      }),
                    ),
                  ],
                ],
              ),
            )
          else
            for (final r in list)
              GlassTouch(
                borderRadius: BorderRadius.circular(16),
                onTap: () => openSession(context, r, book, showKcal: premium || progress.kcalFreeFor(r)),
                child: HistoryRow(record: r, locale: locale, showKcal: premium || progress.kcalFreeFor(r)),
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
              color: (r.isMind ? EvenlyColors.breath : EvenlyColors.move).withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(r.isMind ? Icons.spa_rounded : Icons.fitness_center_rounded, color: r.isMind ? EvenlyColors.breath : EvenlyColors.move, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(recordTitle(r), style: EvenlyText.bodyStrong, maxLines: 1, overflow: TextOverflow.ellipsis),
                Text('${evDateTime(r.at, locale)} · $duration$kcal', style: EvenlyText.small),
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

/// Nefes seansının adı seçili dilde; antrenmanlar kaydedildiği dilde kalır.
String recordTitle(SessionRecord r) {
  final e = r.ref == null ? null : MindCatalog.exercises().where((x) => x.type.name == r.ref).firstOrNull;
  return e == null ? r.title : MindCatalog.shortName(e);
}

/// Tek seansın ayrıntısı; yalnız kayıtta olan değerler yazılır.
Future<void> showSessionSheet(BuildContext context, SessionRecord r, {bool showKcal = false}) {
  final locale = context.locale.toString();
  final facts = [
    ('ev.history.detailDuration'.tr(), r.isMind ? elapsedLabel(r.seconds) : minutesLabel((r.seconds / 60).round().clamp(1, 999))),
    if (!r.isMind && r.exercises > 0) ('ev.history.detailExercises'.tr(), '${r.exercises}'),
    if (!r.isMind && showKcal && (r.kcal ?? 0) > 0) ('ev.history.detailEnergy'.tr(), 'ev.energy.kcal'.tr(args: ['${r.kcal}'])),
    if (r.effort != null) ('ev.history.detailEffort'.tr(), 'ev.effort.${r.effort!.name}'.tr()),
  ];
  final notes = [
    if (!r.isMind && !r.full) (Icons.timelapse_rounded, 'ev.history.detailPartial'.tr()),
    if (r.camera) (Icons.videocam_outlined, 'ev.history.detailCamera'.tr()),
  ];
  return showEvSheet<void>(
    context,
    title: recordTitle(r),
    subtitle: '${DateFormat.yMMMMEEEEd(locale).format(r.at)}, ${DateFormat('HH:mm').format(r.at)}',
    builder:
        (_) => SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (label, value) in facts)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: Text(label, style: GlassType.body)),
                      const SizedBox(width: 16),
                      Expanded(child: Text(value, style: GlassType.strong(17), textAlign: TextAlign.end)),
                    ],
                  ),
                ),
              for (final (icon, text) in notes)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  child: Row(
                    children: [
                      Icon(icon, size: 20, color: GlassColors.amber),
                      const SizedBox(width: 12),
                      Expanded(child: Text(text, style: GlassType.body)),
                    ],
                  ),
                ),
              const SizedBox(height: 14),
            ],
          ),
        ),
  );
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
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          Row(
            children: [
              for (var i = 0; i < 7; i++)
                Expanded(
                  child: Center(
                    child: Text(
                      DateFormat('E', locale).format(addDays(weekStart, i)).characters.take(2).toString(),
                      style: GlassType.soft,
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
                DateFormat.MMMMd(locale).format(day),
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
                          color: body ? GlassColors.mint : (sel ? const Color(0x1FEDF7F0) : Colors.transparent),
                          border: !body && mind
                              ? Border.all(color: GlassColors.amber, width: 2)
                              : (today || sel ? Border.all(color: sel ? EvenlyColors.text : GlassColors.mint, width: 1.5) : null),
                        ),
                        child: Text('${day.day}', style: GlassType.strong(14).copyWith(color: body ? GlassColors.onMint : EvenlyColors.text)),
                      ),
                      if (body && mind)
                        Positioned(
                          bottom: 0,
                          right: 4,
                          child: Container(
                            width: 11,
                            height: 11,
                            decoration: BoxDecoration(
                              color: GlassColors.amber,
                              shape: BoxShape.circle,
                              border: Border.all(color: GlassColors.baseMid, width: 2),
                            ),
                          ),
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
      Row(mainAxisSize: MainAxisSize.min, children: [dot(GlassColors.mint), const SizedBox(width: 6), Text('ev.history.workout'.tr(), style: GlassType.soft)]),
      Row(mainAxisSize: MainAxisSize.min, children: [
        dot(Colors.transparent, ring: GlassColors.amber),
        const SizedBox(width: 6),
        Text('ev.history.breath'.tr(), style: GlassType.soft),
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
        Text('ev.progress.coachHistory'.tr(), style: GlassType.section),
        const SizedBox(height: 10),
        for (final r in records)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                const Icon(Icons.videocam_outlined, color: GlassColors.amber, size: 22),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(content.exercise(r.exerciseId)?.name.of(lang) ?? r.exerciseId, style: GlassType.strong(16)),
                      Text(
                        '${evDateTime(r.at, locale)} · ${countText('ev.unit.reps', r.reps)} (${'ev.source.${r.source.name}'.tr()})',
                        style: GlassType.soft,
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

/// Haftalık enerji. Analiz premium; değer ücretsiz kullanıcıya üretilmez
/// ([kcal] null).
class _Energy extends StatelessWidget {
  final int? kcal;
  const _Energy({required this.kcal});

  @override
  Widget build(BuildContext context) => GlassPanel(
    padding: const EdgeInsets.fromLTRB(GlassSpace.inset, 14, GlassSpace.inset, 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(kcal == null ? 'ev.energy.weekTitle'.tr() : 'ev.energy.week'.tr(args: ['$kcal']), style: GlassType.strong(15)),
        if (kcal == null) const KcalLockedNote() else const EnergyNote(kcal: 0, showValue: false),
      ],
    ),
  );
}
