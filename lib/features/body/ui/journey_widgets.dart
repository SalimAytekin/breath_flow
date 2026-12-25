import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../constants/count_text.dart';
import '../../../evenly/assets/evenly_assets.dart';
import '../../../evenly/glass/evenly_glass.dart';
import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../application/body_state.dart';
import '../domain/body_models.dart';
import '../domain/checkpoint.dart';
import '../domain/journey.dart';
import 'body_common.dart';
import '../domain/session_options.dart';
import 'body_labels.dart';
import 'checkpoint_screen.dart';
import 'coach_message_widgets.dart';
import 'gains_widgets.dart';
import 'package:breathe_flow/utils/locale_case.dart';
import 'package:breathe_flow/evenly/widgets/word_text.dart';

/// Hedef Yolculuğu arayüzü: özet (onboarding sonu, harita başı), Bugün kartı ve harita.

String phaseLabel(JourneyPhase p) => 'ev.journey.phase.${p.name}'.tr();

Color phaseColor(JourneyPhase p) => switch (p) {
  JourneyPhase.foundation => EvenlyColors.move,
  JourneyPhase.development => EvenlyColors.coach,
  JourneyPhase.strength => EvenlyColors.breath,
  JourneyPhase.maintenance => EvenlyColors.textMuted,
};

/// Gün odağına uygun program fotoğrafı.
AssetSlot dayFocusImage(DayFocus f) => EvenlyAssets.program(switch (f) {
  DayFocus.lowerCore || DayFocus.lower => 'lower_body',
  DayFocus.upper => 'bodyweight_strength',
  DayFocus.fullA => 'bodyweight_strength',
  DayFocus.fullB => 'dumbbell_strength',
  DayFocus.fullConditioning => 'conditioning_base',
  DayFocus.conditioningCore => 'tempo_up',
  DayFocus.activeRecovery => 'morning_opener',
  DayFocus.postureBack => 'back_scapula',
  DayFocus.postureNeck => 'neck_shoulder_break',
  DayFocus.coreHips => 'core_pelvis',
  DayFocus.mobilityFlow => 'flexible_mobile',
  DayFocus.balanceLegs => 'balance_daily',
});

/// Haftada n gün için önerilen hafta günleri (1 = Pazartesi).
List<int> suggestedWeekdays(int days) => JourneyPlanner.defaultWeekdays(days);

String weekdayShort(BuildContext context, int weekday) => DateFormat.E(context.locale.toString()).format(DateTime(2024, 1, weekday)); // 1 Ocak 2024 Pazartesi

String durationLabel(JourneyPlan plan) {
  final w = plan.weight;
  if (w != null) {
    // Plan kilo hızından uzun olabilir (ör. kas hedefi en az 12 hafta).
    final lo = w.minWeeks.clamp(JourneyPlanner.minLossWeeks, JourneyPlanner.maxLossWeeks).clamp(plan.totalWeeks, 99);
    final hi = w.maxWeeks.clamp(lo, JourneyPlanner.maxLossWeeks + 8);
    if (hi <= lo) return countText('ev.journey.weeksN', lo);
    return 'ev.journey.weeksRange'.tr(args: ['$lo', '$hi']);
  }
  return countText('ev.journey.weeksN', plan.totalWeeks);
}

/// Fazları süreleriyle orantılı gösteren çubuk. [currentWeek] verilirse işaretlenir.
class PhaseBar extends StatelessWidget {
  final JourneyPlan plan;
  final int? currentWeek;
  const PhaseBar({super.key, required this.plan, this.currentWeek});

  @override
  Widget build(BuildContext context) {
    final spans = plan.phases.where((p) => p.weeks > 0).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            for (var i = 0; i < spans.length; i++) ...[
              Expanded(
                flex: spans[i].weeks,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: SizedBox(
                        height: 10,
                        child: LayoutBuilder(
                          builder: (context, c) {
                            final s = spans[i];
                            final cw = currentWeek;
                            final fill =
                                cw == null
                                    ? 1.0
                                    : cw >= s.endWeek
                                    ? 1.0
                                    : cw < s.startWeek
                                    ? 0.0
                                    : (cw - s.startWeek) / s.weeks;
                            return Stack(
                              children: [
                                Container(color: phaseColor(s.phase).withValues(alpha: cw == null ? 0.85 : 0.22)),
                                if (cw != null)
                                  TweenAnimationBuilder<double>(
                                    tween: Tween(begin: 0, end: fill),
                                    duration: const Duration(milliseconds: 900),
                                    curve: Curves.easeOutCubic,
                                    builder: (_, v, __) => Container(width: c.maxWidth * v, color: phaseColor(s.phase)),
                                  ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (i < spans.length - 1) const SizedBox(width: 4),
            ],
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 16,
          runSpacing: 6,
          children: [
            for (final p in spans)
              Text.rich(
                TextSpan(
                  children: [
                    WidgetSpan(
                      alignment: PlaceholderAlignment.middle,
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(end: 6),
                        child: SizedBox.square(dimension: 8, child: DecoratedBox(decoration: BoxDecoration(color: phaseColor(p.phase), shape: BoxShape.circle))),
                      ),
                    ),
                    TextSpan(text: phaseLabel(p.phase), style: GlassType.strong(14)),
                    TextSpan(text: '  ${countText('ev.journey.weeksN', p.weeks)}'),
                  ],
                ),
                style: GlassType.soft,
              ),
          ],
        ),
      ],
    );
  }
}

/// Haftalık plan listesi: önerilen gün + odak adı.
class WeekPlanList extends StatelessWidget {
  final JourneyPlan plan;
  final int? doneThisWeek;
  /// Gösterilecek hafta günleri; verilmezse profildeki antrenman günleri.
  final List<int>? weekdays;
  const WeekPlanList({super.key, required this.plan, this.doneThisWeek, this.weekdays});

  @override
  Widget build(BuildContext context) {
    final lang = evLang(context);
    final picked = weekdays ?? context.read<BodyProfile>().weekdays;
    final days = picked.length == plan.week.length ? picked : suggestedWeekdays(plan.week.length);
    return Column(
      children: [
        for (var i = 0; i < plan.week.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              children: [
                SizedBox(width: 44, child: WordText(weekdayShort(context, days[i]), style: GlassType.strong(15))),
                Expanded(child: Text(plan.dayTitle(i).of(lang), style: GlassType.body.copyWith(color: EvenlyColors.text))),
                if (doneThisWeek != null)
                  Icon(
                    i < doneThisWeek! ? Icons.check_circle_rounded : (i == doneThisWeek ? Icons.radio_button_checked_rounded : Icons.circle_outlined),
                    size: 20,
                    color: i <= doneThisWeek! ? GlassColors.mint : GlassColors.textSoft,
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Sıradaki kontrol noktasına kalan hafta (başlangıçta ilk durak: 4 hafta).
int _weeksToStop(JourneyPlan plan, int? currentWeek) {
  final from = currentWeek ?? 0;
  for (var w = from + 1; w <= plan.totalWeeks; w++) {
    if (plan.isCheckpointWeek(w)) return w - from;
  }
  return (plan.totalWeeks - from).clamp(1, 99);
}

/// Onboarding sonu: hedef, ilk durak, fazlar ve haftalık plan.
class JourneyOverview extends StatelessWidget {
  final JourneyPlan plan;
  final int? currentWeek;
  final List<int>? weekdays;
  const JourneyOverview({super.key, required this.plan, this.currentWeek, this.weekdays});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('ev.journey.goal'.tr(), style: GlassType.soft),
      Text(plan.goals.map((g) => g.label).join(' + '), style: GlassType.cardTitle),
      const SizedBox(height: 18),
      // Yakın hedef önde: 16 hafta değil, "4 hafta sonra ilk durak".
      Text((currentWeek == null ? 'ev.journey.firstStop' : 'ev.journey.nextStop').tr(), style: GlassType.soft),
      Text(countText('ev.journey.weeksN', _weeksToStop(plan, currentWeek)), style: GlassType.strong(34)),
      const SizedBox(height: 2),
      Text('ev.journey.stopSub'.tr(), style: GlassType.body),
      const SizedBox(height: 18),
      PhaseBar(plan: plan, currentWeek: currentWeek),
      const SizedBox(height: 12),
      Text('ev.journey.totalLine'.tr(args: [durationLabel(plan)]), style: GlassType.strong(15)),
      _WeightNotes(plan: plan),
      const SizedBox(height: 28),
      Text('ev.journey.yourWeek'.tr(), style: GlassType.section),
      const SizedBox(height: 6),
      WeekPlanList(plan: plan, weekdays: weekdays),
    ],
  );
}

/// Kilo hedefinde hız ve beslenme notu; diğer hedeflerde boş.
class _WeightNotes extends StatelessWidget {
  final JourneyPlan plan;
  const _WeightNotes({required this.plan});

  @override
  Widget build(BuildContext context) {
    final w = plan.weight;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (w != null) ...[
          const SizedBox(height: 6),
          Text(
            'ev.journey.rateNote'.tr(
              args: [evNumber(w.weeklyRate, context.locale.toString()), w.kgToLose.round().toString()],
            ),
            style: GlassType.body,
          ),
        ],
        if (plan.primary == Goal.loseWeight) ...[const SizedBox(height: 6), Text('ev.journey.weightDisclaimer'.tr(), style: GlassType.soft)],
      ],
    );
  }
}

/// Bugün: sıradaki yolculuk seansı.
class JourneyNextCard extends StatelessWidget {
  const JourneyNextCard({super.key});

  @override
  Widget build(BuildContext context) {
    context.watch<BodyProgress>();
    context.watch<BodyProfile>();
    final plan = journeyPlan(context);
    final pos = journeyPosition(context, plan);
    final s = buildJourneySession(context);
    final full = plan.dayTitle(pos.day).of(evLang(context));
    // "Üst vücut (göğüs, sırt ve kollar)" → başlık + açıklama; metin aynı kalır.
    final p = RegExp(r'^(.*?)\s*\((.*)\)$').firstMatch(full);
    final detail = p?.group(2);
    return GlassPhotoCard(
      slot: dayFocusImage(plan.week[pos.day]),
      onTap: () => openJourneySession(context),
      semanticsLabel: '${'ev.journey.next'.tr()}: $full',
      text: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExcludeSemantics(child: Text(p?.group(1) ?? full, style: GlassType.hero)),
          if (detail != null) ...[
            const SizedBox(height: 2),
            ExcludeSemantics(child: Text('${detail.characters.first.upperIn(context)}${detail.characters.skip(1)}', style: GlassType.body)),
          ],
          const SizedBox(height: 8),
          GlassMeta(strong: minutesLabel(s.totalMinutes), rest: sessionCountsLabel(sessionCounts(s))),
          CoachAvailableTag(exercises: s.items.map((i) => i.exercise)),
          const SizedBox(height: 16),
        ],
      ),
      actions: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GlassButton('ev.common.previewStart'.tr(), icon: Icons.play_arrow_rounded, onPressed: () => openJourneySession(context)),
          const SizedBox(height: 6),
          _JourneyFoot(plan: plan, week: pos.week, index: pos.index),
        ],
      ),
    );
  }
}

/// Yolculuğun yeri: fazlara bölünmüş haftalık şerit ve adıyla harita bağlantısı.
class _JourneyFoot extends StatelessWidget {
  final JourneyPlan plan;
  final int week;
  final int index;
  const _JourneyFoot({required this.plan, required this.week, required this.index});

  @override
  Widget build(BuildContext context) {
    final weeks = plan.totalWeeks;
    final running = week < weeks;
    final where = [
      running ? 'ev.journey.weekProgress'.tr(args: ['${week + 1}', '$weeks']) : 'ev.journey.weekN'.tr(args: ['${week + 1}']),
      phaseLabel(plan.phaseAt(week).phase),
      if (plan.isRecoveryWeek(week)) 'ev.journey.recovery'.tr(),
    ].join(' · ');
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: GlassTouch(
            borderRadius: BorderRadius.circular(14),
            strength: 0.12,
            onTap: () => Navigator.of(context).push(EvPageRoute(builder: (_) => const JourneyMapScreen())),
            child: Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 18),
              child: Column(
                children: [
                  if (running) ...[
                    GlassTrack(value: index / (weeks * plan.week.length), groups: [for (var w = 0; w < weeks; w++) plan.phaseAt(w).phase], current: week),
                    const SizedBox(height: 11),
                  ],
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 12,
                      runSpacing: 6,
                      children: [
                        Text(where, style: GlassType.soft),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('ev.journey.map'.tr(), style: GlassType.soft.copyWith(color: GlassColors.mintText)),
                            const SizedBox(width: 5),
                            const Align(widthFactor: 0.5, heightFactor: 1, child: Icon(Icons.chevron_right_rounded, size: 18, color: GlassColors.mintText)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ),
    );
  }
}

/// Yolculuk haritası: fazlar ve haftalar dikey bir yol üzerinde.
class JourneyMapScreen extends StatefulWidget {
  const JourneyMapScreen({super.key});

  @override
  State<JourneyMapScreen> createState() => _JourneyMapScreenState();
}

/// Yol, sayfa açılınca yukarıdan aşağı çizilerek gelir: her hafta noktası
/// sırayla belirir, ardından bir sonrakine giden çizgi uzar. Tek denetleyici.
class _JourneyMapScreenState extends State<JourneyMapScreen> with SingleTickerProviderStateMixin {
  static const _segmentMs = 420;
  late final AnimationController _c = AnimationController(vsync: this);
  int _nodes = 0;
  bool _started = false;

  int get _stepMs => _nodes <= 1 ? 0 : (1500 / _nodes).clamp(40, 110).round();

  Animation<double> _reveal(int i) {
    final total = _c.duration!.inMilliseconds;
    final start = i * _stepMs / total;
    return CurvedAnimation(parent: _c, curve: Interval(start.clamp(0.0, 1.0), ((i * _stepMs + _segmentMs) / total).clamp(0.0, 1.0), curve: Curves.easeOutCubic));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _start(int nodes) {
    if (_started) return;
    _started = true;
    _nodes = nodes;
    _c.duration = Duration(milliseconds: nodes * _stepMs + _segmentMs);
    if (evReduceMotion(context)) {
      _c.value = 1;
    } else {
      _c.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    context.watch<BodyProgress>();
    context.watch<BodyProfile>();
    final plan = journeyPlan(context);
    final pos = journeyPosition(context, plan);
    final progress = context.read<BodyProgress>();
    final start = progress.journeyAt ?? DateTime.now();
    final end = start.add(Duration(days: plan.totalWeeks * 7));
    final locale = context.locale.toString();
    final lang = evLang(context);
    final weeks = plan.totalWeeks;
    final baseline = Checkpoints.baseline(progress.journeyCheckpoints);
    _start(weeks + 1);
    final toStop = _weeksToStop(plan, pos.week);
    return EvPage(
      title: 'ev.journey.map'.tr(),
      behindBar: true,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          EvSceneHeader(
            EvenlyAssets.goal(plan.primary.name).path,
            height: EvSceneHeader.fit(context),
            alignment: Alignment.center,
            textFrom: 0.62,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(plan.goals.map((g) => g.label).join(' + '), style: GlassType.strong(16).copyWith(color: GlassColors.mintText)),
                Text(
                  pos.week >= weeks ? phaseLabel(JourneyPhase.maintenance) : 'ev.journey.weekOf'.tr(args: ['${pos.week + 1}']),
                  style: GlassType.strong(42),
                ),
                Text(
                  pos.week >= weeks
                      ? 'ev.journey.phaseDesc.maintenance'.tr()
                      : plan.isCheckpointWeek(pos.week) && progress.checkpointFor(pos.week) == null
                      ? 'ev.check.dueTitle'.tr()
                      : toStop == 1
                      ? 'ev.journey.stopInOne'.tr()
                      : 'ev.journey.stopIn'.tr(args: ['$toStop']),
                  style: GlassType.body.copyWith(fontSize: 16),
                ),
                const SizedBox(height: 20),
                PhaseBar(plan: plan, currentWeek: pos.week),
                const SizedBox(height: 12),
                Text(
                  '${'ev.journey.totalOf'.tr(args: [durationLabel(plan)])} · ${'ev.journey.estEnd'.tr(args: [DateFormat.yMMMMd(locale).format(end)])}',
                  style: GlassType.soft,
                ),
                _WeightNotes(plan: plan),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: EvenlySpace.page),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 28),
                Semantics(header: true, child: Text('ev.journey.path'.tr(), style: GlassType.section)),
                const SizedBox(height: 6),
                for (var w = 0; w <= weeks; w++)
                  _WeekNode(
                    plan: plan,
                    week: w,
                    state: w < pos.week ? _NodeState.done : (w == pos.week ? _NodeState.current : _NodeState.future),
                    isFirstOfPhase: w == 0 || plan.phaseAt(w).phase != plan.phaseAt(w - 1).phase,
                    isLast: w == weeks,
                    doneThisWeek: w == pos.week ? pos.day : null,
                    lang: lang,
                    result: plan.isCheckpointWeek(w) ? progress.checkpointFor(w) : null,
                    baseline: baseline,
                    reveal: _reveal(w),
                  ),
                const SizedBox(height: 20),
                const JourneyReminderTile(),
                const SizedBox(height: 8),
                // Beklenen kazanımlar ölçüm sonucu değildir: açılır bilgi olarak.
                Theme(
                  data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    childrenPadding: const EdgeInsets.only(bottom: 8),
                    iconColor: GlassColors.mint,
                    collapsedIconColor: GlassColors.textSoft,
                    title: Text('ev.gain.expectedTitle'.tr(), style: GlassType.strong(16)),
                    subtitle: Text('ev.gain.expectedSub'.tr(), style: GlassType.soft),
                    children: [GainsTimelineCard(goals: context.read<BodyProfile>().goals, week: pos.week)],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

enum _NodeState { done, current, future }

class _WeekNode extends StatelessWidget {
  final JourneyPlan plan;
  final int week;
  final _NodeState state;
  final bool isFirstOfPhase;
  final bool isLast;
  final int? doneThisWeek;
  final String lang;
  final CheckpointResult? result;
  final CheckpointResult? baseline;

  /// 0..1: noktanın belirmesi ve alttaki çizginin uzaması.
  final Animation<double> reveal;
  const _WeekNode({
    this.result,
    this.baseline,
    this.reveal = kAlwaysCompleteAnimation,
    required this.plan,
    required this.week,
    required this.state,
    required this.isFirstOfPhase,
    required this.isLast,
    required this.doneThisWeek,
    required this.lang,
  });

  @override
  Widget build(BuildContext context) {
    final phase = plan.phaseAt(week).phase;
    final color = phaseColor(phase);
    final maintenance = phase == JourneyPhase.maintenance;
    final tags = [if (plan.isCheckpointWeek(week)) 'ev.journey.checkpoint'.tr(), if (plan.isRecoveryWeek(week)) 'ev.journey.recovery'.tr()];
    final r = result;
    final Widget? results = r == null || r.values.isEmpty
        ? null
        : Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final e in r.values.entries)
                CheckResultRow(
                  test: e.key,
                  value: e.value,
                  variant: r.pushUpVariant,
                  delta: baseline == null || identical(baseline, r)
                      ? null
                      : Checkpoints.compare(baseline!, r).where((d) => d.test == e.key).firstOrNull,
                ),
            ],
          ),
        );
    final due = state == _NodeState.current && plan.isCheckpointWeek(week) && r == null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isFirstOfPhase)
          Padding(
            padding: const EdgeInsets.only(top: 14, bottom: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(phaseLabel(phase), style: GlassType.strong(17).copyWith(color: color)),
                if (!maintenance) Text('ev.journey.phaseDesc.${phase.name}'.tr(), style: GlassType.soft),
              ],
            ),
          ),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 34,
                child: Column(
                  children: [
                    AnimatedBuilder(
                      animation: reveal,
                      builder: (_, child) {
                        final v = (reveal.value * 2.2).clamp(0.0, 1.0); // nokta, çizgiden önce
                        return Opacity(opacity: v, child: Transform.scale(scale: 0.4 + 0.6 * v, child: child));
                      },
                      child: _Dot(state: state, color: color),
                    ),
                    if (!isLast)
                      Expanded(
                        child: SizedBox(
                          width: 3,
                          child: CustomPaint(painter: _PathPainter(reveal, state == _NodeState.done ? color : const Color(0x40EDF7F0))),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child:
                      state == _NodeState.current
                          ? GlassPanel(
                            shadow: false,
                            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  maintenance ? phaseLabel(phase) : '${'ev.journey.weekN'.tr(args: ['${week + 1}'])} · ${'ev.journey.you'.tr()}',
                                  style: GlassType.strong(18),
                                ),
                                if (tags.isNotEmpty) Text(tags.join(' · '), style: GlassType.strong(14).copyWith(color: GlassColors.amber)),
                                const SizedBox(height: 6),
                                WeekPlanList(plan: plan, doneThisWeek: doneThisWeek),
                                if (results != null) results,
                                if (due) ...[
                                  const SizedBox(height: 10),
                                  EvButton('ev.check.begin'.tr(), kind: EvButtonKind.breath, icon: Icons.flag_rounded, onPressed: () => openCheckpoint(context, week)),
                                ],
                              ],
                            ),
                          )
                          : Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  maintenance ? phaseLabel(phase) : 'ev.journey.weekN'.tr(args: ['${week + 1}']),
                                  style: GlassType.strong(16).copyWith(color: state == _NodeState.done ? null : GlassColors.textSoft),
                                ),
                                if (maintenance)
                                  Text('ev.journey.phaseDesc.maintenance'.tr(), style: GlassType.soft)
                                else if (tags.isNotEmpty)
                                  Text(tags.join(' · '), style: GlassType.soft.copyWith(color: plan.isCheckpointWeek(week) ? GlassColors.amber : null)),
                                if (results != null) results,
                              ],
                            ),
                          ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// İki hafta arasındaki yol parçası; [reveal] ile yukarıdan aşağı uzar.
class _PathPainter extends CustomPainter {
  final Animation<double> reveal;
  final Color color;
  _PathPainter(this.reveal, this.color) : super(repaint: reveal);

  @override
  void paint(Canvas canvas, Size size) {
    final v = ((reveal.value - 0.3) / 0.7).clamp(0.0, 1.0);
    if (v <= 0) return;
    final h = (size.height - 4) * v;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(0, 2, size.width, h), const Radius.circular(2)),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_PathPainter old) => old.color != color || old.reveal != reveal;
}

/// Harita noktası; bulunulan hafta yavaşça nabız gibi atar.
class _Dot extends StatefulWidget {
  final _NodeState state;
  final Color color;
  const _Dot({required this.state, required this.color});

  @override
  State<_Dot> createState() => _DotState();
}

class _DotState extends State<_Dot> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.of(context).disableAnimations;
    if (widget.state == _NodeState.current && !still) {
      if (!_c.isAnimating) _c.repeat(reverse: true);
    } else {
      _c.stop();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.color;
    return switch (widget.state) {
      _NodeState.done => Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(color: c, shape: BoxShape.circle),
        child: const Icon(Icons.eco_rounded, size: 15, color: EvenlyColors.background),
      ),
      _NodeState.future => Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: const Color(0x40EDF7F0), width: 2)),
      ),
      _NodeState.current => AnimatedBuilder(
        animation: _c,
        builder:
            (_, __) => Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: c,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: c.withValues(alpha: 0.55 * (1 - _c.value)), blurRadius: 4 + 14 * _c.value, spreadRadius: 6 * _c.value)],
              ),
              child: const Icon(Icons.spa_rounded, size: 16, color: EvenlyColors.background),
            ),
      ),
    };
  }
}
