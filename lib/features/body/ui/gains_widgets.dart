import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../constants/count_text.dart';
import '../../../evenly/glass/evenly_glass.dart';
import '../../../evenly/progress/progress_growth.dart' show BadgeMedal;
import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/ev_sheet.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../application/body_state.dart';
import '../application/gains.dart';
import '../domain/body_models.dart';
import 'body_common.dart';
import 'body_labels.dart';
import 'checkpoint_screen.dart' show checkName;
import 'package:breathe_flow/utils/locale_case.dart';
import 'package:breathe_flow/evenly/widgets/word_text.dart';

/// "Neler kazanıyorsun": hedefe göre üç aşama. [week] verilirse o aşama
/// "Şu an buradasın" olarak işaretlenir; verilmezse (onboarding) ileriye bakar.
class GainsTimelineCard extends StatefulWidget {
  final List<Goal> goals;
  final int? week;
  final bool showImprovement;
  const GainsTimelineCard({super.key, required this.goals, this.week, this.showImprovement = true});

  @override
  State<GainsTimelineCard> createState() => _GainsTimelineCardState();
}

class _GainsTimelineCardState extends State<GainsTimelineCard> {
  Goal? _goal;

  @override
  Widget build(BuildContext context) {
    final goals = widget.goals.isEmpty ? const [Goal.posture] : widget.goals;
    final g = goals.contains(_goal) ? _goal! : goals.first;
    final current = widget.week == null ? null : Gains.stageFor(widget.week!);
    final delta = widget.showImprovement ? Gains.bestImprovement(context.watch<BodyProgress>().checkpoints) : null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (goals.length > 1) ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final x in goals) ...[
                    EvChip(x.label, icon: x.icon, selected: x == g, onTap: () => setState(() => _goal = x)),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],
          for (final s in GainStage.values)
            _StageRow(
              stage: s,
              text: Gains.key(g, s).tr(),
              state: current == null ? 0 : (s.index < current.index ? -1 : (s == current ? 1 : 0)),
              last: s == GainStage.late,
            ),
          const SizedBox(height: 4),
          Text('ev.gain.note'.tr(), style: GlassType.soft),
          if (delta != null) ...[
            const SizedBox(height: 12),
            Text('ev.gain.sinceStart'.tr(), style: GlassType.soft),
            Text(
              [
                'ev.gain.testDelta'.tr(args: [checkName(delta.test), '${delta.from}', '${delta.to}']),
                if (delta.percent != null) '+${delta.percent}%',
              ].join('  '),
              style: GlassType.strong(16),
            ),
          ],
        ],
      ),
    );
  }
}

class _StageRow extends StatelessWidget {
  final GainStage stage;
  final String text;

  /// -1 geçti, 0 sırada/ileride, 1 şu an.
  final int state;
  final bool last;
  const _StageRow({required this.stage, required this.text, required this.state, required this.last});

  @override
  Widget build(BuildContext context) {
    final now = state == 1;
    final past = state == -1;
    final dot = now ? GlassColors.mint : (past ? GlassColors.mint.withValues(alpha: 0.5) : GlassColors.trackOff);
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 22,
            child: Column(
              children: [
                const SizedBox(height: 3),
                Container(
                  width: now ? 16 : 12,
                  height: now ? 16 : 12,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: now || past ? dot : Colors.transparent,
                    border: Border.all(color: dot, width: 2),
                  ),
                  child: past ? const Icon(Icons.check_rounded, size: 8, color: GlassColors.onMint) : null,
                ),
                if (!last) Expanded(child: Container(width: 2, margin: const EdgeInsets.symmetric(vertical: 3), color: GlassColors.trackOff)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: last ? 8 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(Gains.stageLabel(stage).tr(),
                            style: GlassType.strong(14).copyWith(color: now ? GlassColors.mintText : GlassColors.textSoft)),
                      ),
                      if (now) Text(' · ${'ev.gain.youAreHere'.tr()}', style: GlassType.strong(14).copyWith(color: GlassColors.mintText)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(text, style: GlassType.body.copyWith(color: now ? EvenlyColors.text : null)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

IconData milestoneIcon(Milestone m) => switch (m) {
      Milestone.first => Icons.flag_rounded,
      Milestone.three => Icons.local_fire_department_rounded,
      Milestone.firstWeek => Icons.event_available_rounded,
      Milestone.ten => Icons.looks_one_rounded,
      Milestone.minutes100 => Icons.timer_rounded,
      Milestone.streak3 => Icons.event_repeat_rounded,
      Milestone.firstStop => Icons.signpost_rounded,
      Milestone.checkpoint => Icons.straighten_rounded,
      Milestone.improved => Icons.trending_up_rounded,
      Milestone.mind5 => Icons.air_rounded,
      Milestone.twentyFive => Icons.military_tech_rounded,
      Milestone.fifty => Icons.emoji_events_rounded,
    };

List<MilestoneState> milestonesOf(BuildContext context, {bool listen = true}) {
  final p = listen ? context.watch<BodyProgress>() : context.read<BodyProgress>();
  final profile = listen ? context.watch<BodyProfile>() : context.read<BodyProfile>();
  final days = p.onJourney ? journeyPlan(context).week.length : profile.daysPerWeek;
  return Milestones.evaluate(p, weeklyGoal: profile.daysPerWeek, journeyDays: days);
}

/// Son kazanılan ve sıradaki rozet (kazanılmamış, en yakın olan).
(MilestoneState? last, MilestoneState? next) badgeHighlights(List<MilestoneState> all) {
  MilestoneState? last, next;
  for (final m in all) {
    if (m.done) {
      last = m;
    } else if (next == null || m.ratio > next.ratio) {
      next = m;
    }
  }
  return (last, next);
}

/// Tüm rozetler: sıradakiler koşulu ve ilerlemesiyle, kazanılanlar yan yana.
/// Dokununca rozetin kendisi açılır.
class BadgesScreen extends StatelessWidget {
  const BadgesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final all = milestonesOf(context);
    final done = [for (final m in all) if (m.done) m];
    // En yakın olan önce.
    final ahead = [for (final m in all) if (!m.done) m]..sort((a, b) => b.ratio.compareTo(a.ratio));
    return EvPage(
      title: 'ev.badge.title'.tr(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 8, EvenlySpace.page, 32),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text('${done.length}', style: GlassType.strong(48)),
              const SizedBox(width: 8),
              Text('/ ${all.length}', style: GlassType.strong(20).copyWith(color: GlassColors.textSoft)),
            ],
          ),
          if (ahead.isNotEmpty) ...[
            const SizedBox(height: 20),
            Semantics(header: true, child: Text('ev.badge.ahead'.tr(), style: GlassType.section)),
            const SizedBox(height: 6),
            for (final m in ahead)
              GlassTouch(
                borderRadius: BorderRadius.circular(20),
                onTap: () => showBadgeSheet(context, m),
                child: Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: _AheadRow(state: m)),
              ),
          ],
          if (done.isNotEmpty) ...[
            const SizedBox(height: 26),
            Semantics(header: true, child: Text('ev.badge.earned'.tr(), style: GlassType.section)),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, c) {
                final scale = MediaQuery.textScalerOf(context).scale(1);
                final cols = c.maxWidth / scale < 260 ? 2 : 3;
                final w = (c.maxWidth - (cols - 1) * 10) / cols;
                return Wrap(
                  spacing: 10,
                  runSpacing: 22,
                  children: [
                    for (final m in done)
                      SizedBox(
                        width: w,
                        child: GlassTouch(
                          borderRadius: BorderRadius.circular(20),
                          onTap: () => showBadgeSheet(context, m),
                          child: Column(
                            children: [
                              BadgeMedal(m, size: 72, halo: false),
                              const SizedBox(height: 8),
                              WordText('ev.badge.${m.m.name}'.tr(), style: GlassType.strong(15).copyWith(height: 1.2), textAlign: TextAlign.center),
                            ],
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _AheadRow extends StatelessWidget {
  final MilestoneState state;
  const _AheadRow({required this.state});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      BadgeMedal(state, size: 58),
      const SizedBox(width: 16),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            WordText('ev.badge.${state.m.name}'.tr(), style: GlassType.strong(16)),
            Text('ev.badge.${state.m.name}Sub'.tr(), style: GlassType.soft),
          ],
        ),
      ),
      const SizedBox(width: 12),
      Text('ev.badge.count'.tr(args: ['${state.current}', '${state.target}']), style: GlassType.strong(15)),
    ],
  );
}

/// Tek rozetin penceresi: simge, koşul ve gerçek ilerleme.
Future<void> showBadgeSheet(BuildContext context, MilestoneState m) => showEvSheet<void>(
  context,
  builder:
      (_) => SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 12),
            BadgeMedal(m, size: 112),
            const SizedBox(height: 18),
            WordText('ev.badge.${m.m.name}'.tr(), style: GlassType.hero, textAlign: TextAlign.center),
            const SizedBox(height: 6),
            Text('ev.badge.${m.m.name}Sub'.tr(), style: GlassType.body.copyWith(fontSize: 16), textAlign: TextAlign.center),
            const SizedBox(height: 16),
            if (m.done)
              Text('ev.badge.earnedState'.tr(), style: GlassType.strong(16).copyWith(color: GlassColors.mintText))
            else
              Text('ev.badge.count'.tr(args: ['${m.current}', '${m.target}']), style: GlassType.strong(24)),
            const SizedBox(height: 20),
          ],
        ),
      ),
);

/// Bugün: hafta başında geçen haftanın kısa özeti.
class WeekRecapCard extends StatelessWidget {
  const WeekRecapCard({super.key});

  @override
  Widget build(BuildContext context) {
    final r = WeekRecap.of(context.watch<BodyProgress>(), weeklyGoal: context.watch<BodyProfile>().daysPerWeek);
    if (r == null) return const SizedBox.shrink();
    final msg = r.goalMet ? 'ev.recap.met' : (r.sessions > r.previousSessions ? 'ev.recap.up' : 'ev.recap.keep');
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: EvCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: EvenlyColors.breath.withValues(alpha: 0.16), shape: BoxShape.circle),
              child: Icon(r.goalMet ? Icons.emoji_events_rounded : Icons.insights_rounded, color: EvenlyColors.breath),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('ev.recap.title'.tr().upperIn(context), style: EvenlyText.overline.copyWith(color: EvenlyColors.breath)),
                  const SizedBox(height: 2),
                  Text(countText('ev.recap.line', r.sessions, args: ['${r.sessions}', minutesLabel(r.minutes)]), style: EvenlyText.bodyStrong),
                  const SizedBox(height: 2),
                  Text(msg.tr(), style: EvenlyText.small),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
