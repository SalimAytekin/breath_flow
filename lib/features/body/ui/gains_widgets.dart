import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../application/body_state.dart';
import '../application/gains.dart';
import '../domain/body_models.dart';
import 'body_common.dart';
import 'body_labels.dart';
import 'checkpoint_screen.dart' show checkName;
import 'package:breathe_flow/utils/locale_case.dart';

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
    return EvCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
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
          Text('ev.gain.note'.tr(), style: EvenlyText.small),
          if (delta != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: EvenlyColors.surfaceMove, borderRadius: BorderRadius.circular(14)),
              child: Row(
                children: [
                  const Icon(Icons.trending_up_rounded, color: EvenlyColors.move),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('ev.gain.sinceStart'.tr().upperIn(context), style: EvenlyText.overline.copyWith(color: EvenlyColors.move)),
                        Text('ev.gain.testDelta'.tr(args: [checkName(delta.test), '${delta.from}', '${delta.to}']), style: EvenlyText.bodyStrong),
                      ],
                    ),
                  ),
                  if (delta.percent != null) EvTag('+${delta.percent}%'),
                ],
              ),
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
    final dot = now ? EvenlyColors.move : (past ? EvenlyColors.move.withValues(alpha: 0.5) : EvenlyColors.line);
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
                  child: past ? const Icon(Icons.check_rounded, size: 8, color: EvenlyColors.onMove) : null,
                ),
                if (!last) Expanded(child: Container(width: 2, margin: const EdgeInsets.symmetric(vertical: 3), color: EvenlyColors.line)),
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
                            style: EvenlyText.overline.copyWith(color: now ? EvenlyColors.move : EvenlyColors.textMuted)),
                      ),
                      if (now) ...[const SizedBox(width: 8), EvTag('ev.gain.youAreHere'.tr())],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(text, style: EvenlyText.body.copyWith(color: now ? EvenlyColors.text : EvenlyColors.textBody)),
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

/// Progress'te kısa rozet özeti: son kazanılan + sıradaki + "Tümünü gör".
class BadgeSummaryCard extends StatelessWidget {
  const BadgeSummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    final all = milestonesOf(context);
    final (last, next) = badgeHighlights(all);
    final done = all.where((m) => m.done).length;
    return EvCard(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (last != null) Expanded(child: _BadgeSlot(title: 'ev.badge.lastEarned'.tr(), state: last)),
              if (last != null && next != null) const SizedBox(width: 10),
              if (next != null) Expanded(child: _BadgeSlot(title: 'ev.badge.next'.tr(), state: next)),
            ],
          ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => Navigator.of(context).push(EvPageRoute(builder: (_) => const BadgesScreen())),
              child: Text('ev.badge.seeAll'.tr(args: ['$done', '${all.length}'])),
            ),
          ),
        ],
      ),
    );
  }
}

class _BadgeSlot extends StatelessWidget {
  final String title;
  final MilestoneState state;
  const _BadgeSlot({required this.title, required this.state});

  @override
  Widget build(BuildContext context) => Column(
        children: [
          Text(title, style: EvenlyText.small, maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 8),
          BadgeTile(state: state),
        ],
      );
}

/// Tüm rozetler.
class BadgesScreen extends StatelessWidget {
  const BadgesScreen({super.key});

  @override
  Widget build(BuildContext context) => EvPage(
        title: 'ev.badge.title'.tr(),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 8, EvenlySpace.page, 32),
          children: const [BadgesGrid()],
        ),
      );
}

/// Rozet ızgarası: kazanılanlar renkli, sıradakiler ilerleme çubuğuyla.
class BadgesGrid extends StatelessWidget {
  const BadgesGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final all = milestonesOf(context);
    final done = all.where((m) => m.done).length;
    return EvCard(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text('ev.badge.count'.tr(args: ['$done', '${all.length}']), style: EvenlyText.caption),
          ),
          const SizedBox(height: 10),
          LayoutBuilder(builder: (context, c) {
            final cols = c.maxWidth > 360 ? 4 : 3;
            final w = (c.maxWidth - (cols - 1) * 8) / cols;
            return Wrap(
              spacing: 8,
              runSpacing: 12,
              children: [for (final m in all) SizedBox(width: w, child: BadgeTile(state: m))],
            );
          }),
        ],
      ),
    );
  }
}

class BadgeTile extends StatelessWidget {
  final MilestoneState state;
  final bool highlight;
  const BadgeTile({super.key, required this.state, this.highlight = false});

  @override
  Widget build(BuildContext context) {
    final done = state.done;
    final name = 'ev.badge.${state.m.name}'.tr();
    final sub = 'ev.badge.${state.m.name}Sub'.tr();
    return Tooltip(
      message: sub,
      triggerMode: TooltipTriggerMode.tap,
      child: Semantics(
        label: '$name. $sub${done ? '' : ' ${state.current}/${state.target}'}',
        excludeSemantics: true,
        child: Column(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: done
                    ? const LinearGradient(colors: [EvenlyColors.moveStrong, EvenlyColors.breath], begin: Alignment.topLeft, end: Alignment.bottomRight)
                    : null,
                color: done ? null : EvenlyColors.surfaceHigh,
                border: Border.all(color: done ? Colors.transparent : EvenlyColors.line),
                boxShadow: highlight ? [BoxShadow(color: EvenlyColors.breath.withValues(alpha: 0.5), blurRadius: 18)] : null,
              ),
              child: Icon(milestoneIcon(state.m), color: done ? EvenlyColors.onMove : EvenlyColors.textFaint, size: 24),
            ),
            const SizedBox(height: 6),
            Text(name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: EvenlyText.small.copyWith(color: done ? EvenlyColors.text : EvenlyColors.textMuted, fontWeight: FontWeight.w600)),
            if (!done) ...[
              const SizedBox(height: 4),
              SizedBox(width: 40, child: EvProgressBar(state.ratio, height: 3)),
            ],
          ],
        ),
      ),
    );
  }
}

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
                  Text('ev.recap.line'.tr(args: ['${r.sessions}', minutesLabel(r.minutes)]), style: EvenlyText.bodyStrong),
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
