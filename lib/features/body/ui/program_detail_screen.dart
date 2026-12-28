import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../constants/count_text.dart';
import '../../../core/analytics/analytics_service.dart';
import '../../../evenly/assets/evenly_assets.dart';
import '../../../evenly/glass/evenly_glass.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../../../evenly/access/evenly_access.dart';
import '../application/body_state.dart';
import '../data/body_content.dart';
import '../domain/body_models.dart';
import '../domain/session_builder.dart';
import '../domain/set_tracking.dart' show isGuided;
import 'body_common.dart';
import 'body_labels.dart';
import 'journey_v2_widgets.dart' show SessionNote;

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
    // Esneme, eklem ve nefes hareketlerinin dozu artmaz.
    final grows = first.block(BlockKind.main).any((it) => !isGuided(it.exercise));
    final locked = !premium && !p.isSessionFree(doneSessions: done);
    final needs = programNeeds(context, p);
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
              if (p.isPlan && !isActive) {
                AnalyticsService.instance.logEvent('program_started', {'program': p.id});
                await context.read<BodyProgress>().startProgram(p.id);
              }
              // Çift dokunuş aynı seansı iki kez açmasın.
              if (context.mounted && (ModalRoute.of(context)?.isCurrent ?? true)) openSession(context, p, next);
            },
          ),
          if (p.isPlan && isActive) EvTextButton('ev.plan.leave'.tr(), onPressed: () => context.read<BodyProgress>().leaveProgram()),
        ],
      ),
      behindBar: true,
      child: LayoutBuilder(
        builder: (context, box) {
          final slot = EvenlyAssets.program(p.id);
          final photo = (MediaQuery.sizeOf(context).height * 0.42).clamp(250.0, 390.0);
          final facts = [
            if (p.isPlan) 'ev.unit.weeks'.tr(args: ['${p.weeks}']),
            if (p.isPlan) 'ev.plan.perWeekN'.tr(args: ['${p.sessionsPerWeek}']),
            programMinutesLabel(context, p),
            levelLabel(p.level),
          ];
          return ListView(
            padding: const EdgeInsets.only(bottom: 32),
            children: [
              Stack(
                children: [
                  EvScene(slot.path, height: photo, alignment: slot.focal),
                  Padding(
                    padding: EdgeInsets.fromLTRB(GlassSpace.page, photo * 0.64, GlassSpace.page, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.goals.map((g) => g.label).join(' · '), style: GlassType.strong(14).copyWith(color: GlassColors.mintText)),
                        Text(p.name.of(lang), style: GlassType.hero),
                        const SizedBox(height: 6),
                        Text(facts.join(' · '), style: GlassType.strong(15)),
                      ],
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: GlassSpace.page),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (p.isPlan && done > 0) ...[
                      const SizedBox(height: 18),
                      EvProgressBar(done / p.totalSessions),
                      const SizedBox(height: 6),
                      Text('ev.plan.sessionsDone'.tr(args: ['$done', '${p.totalSessions}']), style: GlassType.soft),
                    ],
                    const SizedBox(height: 16),
                    Text(p.description.of(lang), style: GlassType.body.copyWith(fontSize: 16)),
                    const SizedBox(height: 8),
                    SessionNote(p.forWhom.of(lang), icon: Icons.people_outline_rounded),
                    if (gear.isNotEmpty)
                      SessionNote(
                        missing.isEmpty
                            ? 'ev.plan.gear'.tr(args: [gear.map((g) => g.label).join(', ')])
                            : 'ev.plan.gearMissing'.tr(args: [missing.map((g) => g.label).join(', ')]),
                        icon: Icons.fitness_center_rounded,
                        color: missing.isEmpty ? GlassColors.mintText : GlassColors.amber,
                      ),
                    if (needs.isNotEmpty) SessionNote('ev.plan.needs'.tr(args: [needs.join(', ')]), icon: Icons.home_outlined),
                    if (first.adaptedCount > 0 || first.removedCount > 0)
                      SessionNote(
                        [
                          if (first.adaptedCount > 0) countText('ev.plan.adaptedCount', first.adaptedCount),
                          if (first.removedCount > 0) countText('ev.plan.removedCount', first.removedCount),
                        ].join(' '),
                        icon: Icons.tune_rounded,
                      ),
                    const SizedBox(height: 26),
                    Text(
                      p.isPlan ? '${'ev.plan.nextSession'.tr(args: ['${next + 1}'])} · ${minutesLabel(first.totalMinutes)}' : 'ev.plan.content'.tr(),
                      style: GlassType.soft,
                    ),
                    Semantics(header: true, child: Text(first.title.of(lang), style: GlassType.section)),
                    for (final k in BlockKind.values)
                      if (first.block(k).isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.only(top: 16, bottom: 2),
                          child: Text('ev.block.${k.name}'.tr(), style: GlassType.strong(15).copyWith(color: GlassColors.mintText)),
                        ),
                        for (final it in first.block(k))
                          ExerciseTile(
                            exercise: it.exercise,
                            camera: false,
                            note: it.adaptedFrom != null ? 'ev.plan.adaptedFrom'.tr(args: [it.adaptedFrom!.name.of(lang)]) : null,
                            trailingText: it.sets > 1 ? '${it.sets} × ${dosageLabel(it.dosage)}' : dosageLabel(it.dosage),
                          ),
                      ],
                    if (p.isPlan && p.sessions.length > 1) ...[
                      const SizedBox(height: 26),
                      Semantics(header: true, child: Text('ev.plan.rotation'.tr(), style: GlassType.section)),
                      const SizedBox(height: 4),
                      Text((grows ? 'ev.plan.rotationDesc' : 'ev.plan.rotationSame').tr(args: ['${p.sessions.length}']), style: GlassType.body),
                      const SizedBox(height: 10),
                      for (final (i, s) in p.sessions.indexed)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(width: 30, child: Text('${i + 1}', style: GlassType.strong(18).copyWith(color: GlassColors.mintText))),
                              Expanded(child: Text(s.name.of(lang), style: GlassType.strong(16))),
                            ],
                          ),
                        ),
                    ],
                    if (p.goals.contains(Goal.loseWeight)) ...[const SizedBox(height: 22), Text('ev.body.weightNote'.tr(), style: GlassType.soft)],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
