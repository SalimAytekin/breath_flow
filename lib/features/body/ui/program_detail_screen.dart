import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../../../evenly/access/evenly_access.dart';
import '../application/body_state.dart';
import '../data/body_content.dart';
import '../domain/body_models.dart';
import '../domain/session_builder.dart';
import 'body_common.dart';
import 'body_labels.dart';

class ProgramDetailScreen extends StatelessWidget {
  final Program program;
  const ProgramDetailScreen({super.key, required this.program});

  @override
  Widget build(BuildContext context) {
    final lang = evLang(context);
    final p = program;
    final progress = context.watch<BodyProgress>();
    final premium = context.watch<EvenlyAccess>().isPremium;
    final done = progress.completedFor(p.id);
    final isActive = progress.activeProgramId == p.id;
    final next = p.isPlan ? done.clamp(0, p.totalSessions - 1) : 0;
    final first = buildFor(context, p, next);
    final locked = !premium && !p.isSessionFree(doneSessions: done);
    final gear = context.read<BodyContent>().gearFor(p).toList()..sort((a, b) => a.index.compareTo(b.index));
    final owned = context.watch<BodyProfile>().equipment;
    final missing = gear.where((g) => !owned.contains(g)).toList();

    return EvPage(
      title: p.isPlan ? 'ev.plan.plan'.tr() : 'ev.plan.single'.tr(),
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          EvButton(
            locked
                ? 'ev.plan.unlock'.tr()
                : (p.isPlan && !isActive)
                    ? (progress.activeProgramId != null ? 'ev.plan.switchTo'.tr() : 'ev.plan.startPlan'.tr())
                    : 'ev.plan.startSession'.tr(args: ['${next + 1}']),
            icon: locked ? Icons.lock_outline_rounded : Icons.play_arrow_rounded,
            onPressed: () async {
              if (locked) {
                showEvenlyPremium(context, source: 'program');
                return;
              }
              if (p.isPlan && !isActive) await context.read<BodyProgress>().startProgram(p.id);
              if (context.mounted) openSession(context, p, next);
            },
          ),
          if (p.isPlan && isActive)
            EvButton('ev.plan.leave'.tr(), kind: EvButtonKind.ghost, onPressed: () => context.read<BodyProgress>().leaveProgram()),
        ],
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 4, EvenlySpace.page, 32),
        children: [
          Wrap(spacing: 8, runSpacing: 8, children: [for (final g in p.goals) EvTag(g.label, icon: g.icon)]),
          const SizedBox(height: 12),
          Text(p.name.of(lang), style: EvenlyText.display),
          const SizedBox(height: 8),
          Text(p.tagline.of(lang), style: EvenlyText.body.copyWith(color: EvenlyColors.text)),
          const SizedBox(height: 18),
          EvCard(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
            child: Row(
              children: [
                _Stat(value: p.isPlan ? '${p.weeks}' : '1', label: p.isPlan ? 'ev.plan.weeksLabel'.tr() : 'ev.plan.sessionLabel'.tr()),
                _Stat(value: p.isPlan ? '${p.sessionsPerWeek}' : '–', label: 'ev.plan.perWeek'.tr()),
                _Stat(value: '${first.totalMinutes}', label: 'ev.plan.minutes'.tr()),
                _Stat(value: levelLabel(p.level), label: 'ev.plan.level'.tr(), small: true),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(p.description.of(lang), style: EvenlyText.body),
          const SizedBox(height: 12),
          EvMeta(Icons.people_outline_rounded, p.forWhom.of(lang), color: EvenlyColors.textBody),
          if (gear.isNotEmpty) ...[
            const SizedBox(height: 10),
            EvMeta(
              Icons.fitness_center_rounded,
              missing.isEmpty
                  ? 'ev.plan.gear'.tr(args: [gear.map((g) => g.label).join(', ')])
                  : 'ev.plan.gearMissing'.tr(args: [missing.map((g) => g.label).join(', ')]),
              color: missing.isEmpty ? EvenlyColors.textBody : EvenlyColors.breath,
              maxLines: 3,
            ),
          ],
          if (p.premium && done == 0 && !premium) ...[
            const SizedBox(height: 10),
            EvMeta(Icons.lock_open_rounded, (p.isPlan ? 'ev.plan.firstFree' : 'ev.plan.firstUseFree').tr(), color: EvenlyColors.move),
          ],
          if (p.goals.contains(Goal.loseWeight)) ...[
            const SizedBox(height: 10),
            Text('ev.body.weightNote'.tr(), style: EvenlyText.small),
          ],
          if (p.isPlan && done > 0) ...[
            const SizedBox(height: 18),
            EvProgressBar(done / p.totalSessions),
            const SizedBox(height: 6),
            Text('ev.plan.sessionsDone'.tr(args: ['$done', '${p.totalSessions}']), style: EvenlyText.small),
          ],
          if (first.adaptedCount > 0 || first.removedCount > 0) ...[
            const SizedBox(height: 16),
            _AdaptNotice(session: first),
          ],
          const SizedBox(height: 22),
          Text(p.isPlan ? 'ev.plan.nextSession'.tr(args: ['${next + 1}']) : 'ev.plan.content'.tr(), style: EvenlyText.heading),
          const SizedBox(height: 4),
          Text(first.title.of(lang), style: EvenlyText.caption),
          const SizedBox(height: 8),
          for (final k in BlockKind.values)
            if (first.block(k).isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 2),
                child: Text('ev.block.${k.name}'.tr().toUpperCase(), style: EvenlyText.overline.copyWith(color: EvenlyColors.textFaint)),
              ),
              for (final it in first.block(k))
                ExerciseTile(
                  exercise: it.exercise,
                  note: it.adaptedFrom != null ? 'ev.plan.adaptedFrom'.tr(args: [it.adaptedFrom!.name.of(lang)]) : null,
                  trailingText: it.sets > 1 ? '${it.sets} × ${dosageLabel(it.dosage)}' : dosageLabel(it.dosage),
                ),
            ],
          if (p.isPlan && p.sessions.length > 1) ...[
            const SizedBox(height: 22),
            Text('ev.plan.rotation'.tr(), style: EvenlyText.heading),
            const SizedBox(height: 6),
            Text('ev.plan.rotationDesc'.tr(args: ['${p.sessions.length}']), style: EvenlyText.small),
            const SizedBox(height: 8),
            for (final s in p.sessions)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: EvMeta(Icons.circle, s.name.of(lang), color: EvenlyColors.textBody),
              ),
          ],
          const SizedBox(height: 22),
          Text('ev.ex.safety'.tr(), style: EvenlyText.small),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String value;
  final String label;
  final bool small;
  const _Stat({required this.value, required this.label, this.small = false});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value, style: small ? EvenlyText.subheading : EvenlyText.number),
          ),
          const SizedBox(height: 2),
          Text(label, style: EvenlyText.small, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _AdaptNotice extends StatelessWidget {
  final BuiltSession session;
  const _AdaptNotice({required this.session});

  @override
  Widget build(BuildContext context) {
    return EvCard(
      padding: const EdgeInsets.all(14),
      radius: EvenlySpace.radiusTile,
      color: EvenlyColors.surfaceMove,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.tune_rounded, color: EvenlyColors.move, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              [
                if (session.adaptedCount > 0) 'ev.plan.adaptedCount'.tr(args: ['${session.adaptedCount}']),
                if (session.removedCount > 0) 'ev.plan.removedCount'.tr(args: ['${session.removedCount}']),
              ].join(' '),
              style: EvenlyText.small.copyWith(color: EvenlyColors.textBody),
            ),
          ),
        ],
      ),
    );
  }
}
