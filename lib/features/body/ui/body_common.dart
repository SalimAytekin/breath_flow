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
double programCardHeight(BuildContext context, {bool compact = false}) =>
    (compact ? 168 : 196) + 54 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.6);

/// Program kartı (yatay listelerde): fotoğraf kartın tamamını kaplar, ad ve
/// kısa bilgi alttaki koyu geçişin üstünde durur. Açıklama detay sayfasında.
class ProgramCard extends StatelessWidget {
  final Program program;
  final double width;
  const ProgramCard({super.key, required this.program, this.width = 260});

  @override
  Widget build(BuildContext context) {
    final lang = evLang(context);
    final progress = context.watch<BodyProgress>();
    final done = progress.completedFor(program.id);
    final minutes = buildFor(context, program, done.clamp(0, program.totalSessions - 1)).totalMinutes;
    final premium = context.watch<EvenlyAccess>().isPremium;
    final mainGoal = program.goals.isEmpty ? Goal.posture : program.goals.first;
    final name = program.name.of(lang);
    final meta = [
      minutesLabel(minutes),
      if (program.isPlan) 'ev.unit.weeks'.tr(args: ['${program.weeks}']),
      levelLabel(program.level),
    ].join(' · ');
    final Widget? tag = program.premium && !premium
        ? (program.freeWeeks > 0
            ? EvPill('ev.tag.freeStart'.tr(), color: EvenlyColors.move, onColor: EvenlyColors.onMove)
            : EvPill('ev.tag.premium'.tr(), color: EvenlyColors.breath, onColor: EvenlyColors.background, icon: Icons.lock_rounded))
        : (!program.premium ? EvPill('ev.tag.free'.tr(), color: EvenlyColors.background.withValues(alpha: 0.72), onColor: EvenlyColors.move) : null);
    return SizedBox(
      width: width,
      child: Semantics(
        button: true,
        label: '$name. $meta',
        excludeSemantics: true,
        child: Material(
          color: EvenlyColors.surface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(EvenlySpace.radiusCard)),
          child: InkWell(
            onTap: () => openProgram(context, program),
            child: Stack(
              fit: StackFit.expand,
              children: [
                EvArt(EvenlyAssets.program(program.id), fallbackIcon: mainGoal.icon),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [0.3, 0.62, 1.0],
                      colors: [Color(0x00141210), Color(0x99141210), Color(0xF2141210)],
                    ),
                  ),
                ),
                if (tag != null) Positioned(top: 12, right: 12, child: tag),
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 14,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: EvenlyText.heading.copyWith(height: 1.2), maxLines: 2, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 4),
                      Text(meta,
                          style: EvenlyText.small.copyWith(color: EvenlyColors.textBody), maxLines: 1, overflow: TextOverflow.ellipsis),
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
