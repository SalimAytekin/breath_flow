import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/premium_triggers_tr.dart';
import '../../../evenly/assets/evenly_assets.dart';
import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../../../models/premium_trigger.dart';
import '../../../evenly/access/evenly_access.dart';
import '../../../widgets/smart_premium_dialog.dart';
import '../application/body_state.dart';
import '../data/body_content.dart';
import '../domain/body_models.dart';
import '../domain/session_builder.dart';
import 'body_labels.dart';
import 'exercise_detail_screen.dart';
import 'exercise_media.dart';
import 'program_detail_screen.dart';
import 'session_preview_screen.dart';

bool isPremium(BuildContext context) => context.read<EvenlyAccess>().isPremium;

void showEvenlyPremium(BuildContext context) {
  final triggers = PremiumTriggersData.getPredefinedTriggers();
  final t = triggers.firstWhere((t) => t.type == PremiumTriggerType.featureLimit, orElse: () => triggers.first);
  SmartPremiumDialog.show(context, t);
}

/// Bir programın kullanıcıya göre kurulmuş n'inci seansı.
BuiltSession buildFor(BuildContext context, Program p, int index, {SessionLength length = SessionLength.standard}) {
  final content = context.read<BodyContent>();
  final profile = context.read<BodyProfile>();
  final progress = context.read<BodyProgress>();
  final ctx = profile.buildContext(intensityStep: progress.intensityFor(p.id));
  return content.builder.build(p, index, ctx, length: length);
}

/// Seansı başlatır: ücretsiz değilse premium penceresini açar.
void openSession(BuildContext context, Program p, int index) {
  if (!p.isSessionFree(index) && !isPremium(context)) {
    showEvenlyPremium(context);
    return;
  }
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => SessionPreviewScreen(program: p, sessionIndex: index)));
}

void openProgram(BuildContext context, Program p) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => ProgramDetailScreen(program: p)));

void openExercise(BuildContext context, Exercise e) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => ExerciseDetailScreen(exercise: e)));

/// Yatay program listelerinin yüksekliği; yazı ölçeği büyüdükçe artar.
double programCardHeight(BuildContext context) => 150 + 100 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.6);

/// Program kartı (yatay listelerde).
class ProgramCard extends StatelessWidget {
  final Program program;
  final double width;
  const ProgramCard({super.key, required this.program, this.width = 250});

  @override
  Widget build(BuildContext context) {
    final lang = evLang(context);
    final progress = context.watch<BodyProgress>();
    final done = progress.completedFor(program.id);
    final minutes = buildFor(context, program, done.clamp(0, program.totalSessions - 1)).totalMinutes;
    final premium = context.watch<EvenlyAccess>().isPremium;
    final mainGoal = program.goals.isEmpty ? Goal.posture : program.goals.first;
    return SizedBox(
      width: width,
      child: EvCard(
        padding: EdgeInsets.zero,
        onTap: () => openProgram(context, program),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 92,
              child: Stack(fit: StackFit.expand, children: [
                EvArt(
                  EvenlyAssets.program(program.id),
                  fallbackIcon: mainGoal.icon,
                  scrim: EvenlyAssets.has(EvenlyAssets.program(program.id)),
                  radius: const BorderRadius.vertical(top: Radius.circular(EvenlySpace.radiusCard)),
                ),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(mainGoal.icon, color: EvenlyColors.move, size: 28),
                      const Spacer(),
                      if (program.premium && !premium)
                        EvTag(program.freeWeeks > 0 ? 'ev.tag.freeStart'.tr() : 'ev.tag.premium'.tr(),
                            color: program.freeWeeks > 0 ? EvenlyColors.move : EvenlyColors.breath)
                      else if (!program.premium)
                        EvTag('ev.tag.free'.tr()),
                    ],
                  ),
                ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(program.name.of(lang), style: EvenlyText.subheading, maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Text(program.tagline.of(lang), style: EvenlyText.small, maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 12,
                    runSpacing: 4,
                    children: [
                      EvMeta(Icons.schedule_rounded, minutesLabel(minutes)),
                      if (program.isPlan) EvMeta(Icons.calendar_today_rounded, 'ev.unit.weeks'.tr(args: ['${program.weeks}'])),
                      EvMeta(Icons.signal_cellular_alt_rounded, levelLabel(program.level)),
                    ],
                  ),
                  if (program.isPlan && done > 0) ...[
                    const SizedBox(height: 10),
                    EvProgressBar(done / program.totalSessions),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Hareket satırı (kütüphane ve program detayında).
class ExerciseTile extends StatelessWidget {
  final Exercise exercise;
  final String? trailingText;
  final String? note;
  const ExerciseTile({super.key, required this.exercise, this.trailingText, this.note});

  @override
  Widget build(BuildContext context) {
    final lang = evLang(context);
    final cam = exercise.camera.status;
    return InkWell(
      onTap: () => openExercise(context, exercise),
      borderRadius: BorderRadius.circular(EvenlySpace.radiusTile),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            SizedBox(width: 64, height: 64, child: ExerciseMedia(exercise: exercise, height: 64, radius: 16, showLabel: false)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(exercise.name.of(lang), style: EvenlyText.bodyStrong, maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 3),
                  Text(
                    note ?? '${exercise.category.label} · ${levelLabel(exercise.level)}',
                    style: EvenlyText.small,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (cam != CameraStatus.none) ...[
                    const SizedBox(height: 5),
                    EvTag(cam.label, color: cam.color, icon: Icons.center_focus_weak_rounded),
                  ],
                ],
              ),
            ),
            if (trailingText != null) ...[
              const SizedBox(width: 8),
              Text(trailingText!, style: EvenlyText.caption),
            ] else
              const Icon(Icons.chevron_right_rounded, color: EvenlyColors.textFaint),
          ],
        ),
      ),
    );
  }
}

/// İçerik yüklenmediyse gösterilen durum.
class ContentGate extends StatelessWidget {
  final Widget Function(BodyContent content) builder;
  const ContentGate({super.key, required this.builder});

  @override
  Widget build(BuildContext context) {
    final content = context.watch<BodyContent>();
    if (content.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text('ev.common.loadError'.tr(), style: EvenlyText.body, textAlign: TextAlign.center),
        ),
      );
    }
    if (!content.isLoaded) {
      return const Center(child: CircularProgressIndicator(color: EvenlyColors.move));
    }
    return builder(content);
  }
}
