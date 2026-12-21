import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../evenly/mind/breath_setup_screen.dart';
import '../../../evenly/mind/mind_catalog.dart';
import '../../../evenly/theme/evenly_theme.dart';
import '../../../evenly/widgets/evenly_widgets.dart';
import '../../coach/application/coach_support.dart';
import '../../coach/ui/coach_launcher.dart';
import '../application/body_state.dart';
import '../data/body_content.dart';
import '../domain/body_models.dart';
import 'body_common.dart';
import 'body_labels.dart';
import 'custom_session_widgets.dart';
import 'exercise_media.dart';
import 'session_player_screen.dart';

class ExerciseDetailScreen extends StatelessWidget {
  final Exercise exercise;
  const ExerciseDetailScreen({super.key, required this.exercise});

  @override
  Widget build(BuildContext context) {
    final lang = evLang(context);
    final e = exercise;
    final content = context.read<BodyContent>();
    final easier = e.easier == null ? null : content.exercise(e.easier!);
    final harder = e.harder == null ? null : content.exercise(e.harder!);
    final steps = e.steps.of(lang);
    final mistakes = e.mistakes.of(lang);
    final canCoach = CoachLauncher.isAvailable(e);
    final progress = context.watch<BodyProgress>();
    final fav = progress.isFavorite(e.id);
    return EvPage(
      title: e.category.label,
      actions: [
        IconButton(
          tooltip: 'ev.custom.addToSession'.tr(),
          onPressed: () => addExerciseToSession(context, e.id),
          icon: const Icon(Icons.playlist_add_rounded, color: EvenlyColors.text),
        ),
        IconButton(
          tooltip: fav ? 'ev.fav.remove'.tr() : 'ev.fav.add'.tr(),
          onPressed: () {
            HapticFeedback.selectionClick();
            progress.toggleFavorite(e.id);
          },
          icon: Icon(fav ? Icons.favorite_rounded : Icons.favorite_border_rounded, color: fav ? EvenlyColors.move : EvenlyColors.text),
        ),
      ],
      bottom: Row(
        children: [
          if (canCoach) ...[
            Expanded(
              child: EvButton('ev.coach.tryShort'.tr(),
                  kind: EvButtonKind.coach, icon: Icons.center_focus_strong_rounded, onPressed: () => CoachLauncher.start(context, e)),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: EvButton(
              'ev.ex.try'.tr(),
              icon: Icons.play_arrow_rounded,
              kind: canCoach ? EvButtonKind.secondary : EvButtonKind.primary,
              onPressed: () async {
                // Nefes hareketi Mind'ın nefes ekranında açılır.
                final mind = MindCatalog.forBodyExercise(e.id);
                if (mind != null) {
                  Navigator.of(context).push(EvPageRoute(builder: (_) => BreathSetupScreen(exercise: mind)));
                  return;
                }
                final ctx = context.read<BodyProfile>().buildContext();
                final s = content.builder.single(e, ctx);
                final nav = Navigator.of(context);
                await SessionPlayerScreen.beforeStart(context);
                nav.push(EvPageRoute(builder: (_) => SessionPlayerScreen(session: s)));
              },
            ),
          ),
        ],
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(EvenlySpace.page, 4, EvenlySpace.page, 32),
        children: [
          ExerciseMedia(exercise: e, height: 220, animate: true),
          const SizedBox(height: 18),
          Text(e.name.of(lang), style: EvenlyText.title),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              EvTag(levelLabel(e.level), color: EvenlyColors.textBody),
              EvTag(e.position.label, color: EvenlyColors.textBody),
              EvTag(dosageLabel(e.dosage), color: EvenlyColors.move),
              for (final eq in e.equipment.where((x) => x != Equipment.none)) EvTag(eq.label, color: EvenlyColors.textBody, icon: eq.icon),
              if (e.highImpact) EvTag('ev.ex.highImpact'.tr(), color: EvenlyColors.breath),
            ],
          ),
          // Kamera kartı yalnız bu cihazda kamera koçu açılabiliyorsa (F6):
          // desteklemeyen cihazda "bu cihazda yok" kutusu gösterilmez.
          if (coachSupportOf(e) == CoachSupport.available) ...[
            const SizedBox(height: 16),
            _CameraStatusCard(exercise: e),
          ],
          const SizedBox(height: 22),
          Text('ev.ex.how'.tr(), style: EvenlyText.heading),
          const SizedBox(height: 10),
          for (var i = 0; i < steps.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 26,
                    height: 26,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: EvenlyColors.move.withValues(alpha: 0.16), shape: BoxShape.circle),
                    child: Text('${i + 1}', style: EvenlyText.small.copyWith(color: EvenlyColors.move, fontWeight: FontWeight.w800)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(steps[i], style: EvenlyText.body)),
                ],
              ),
            ),
          const SizedBox(height: 8),
          _InfoBlock(icon: Icons.record_voice_over_outlined, title: 'ev.ex.cue'.tr(), text: e.cue.of(lang), color: EvenlyColors.move),
          _InfoBlock(icon: Icons.touch_app_outlined, title: 'ev.ex.feel'.tr(), text: e.feel.of(lang), color: EvenlyColors.breath),
          if (mistakes.isNotEmpty)
            _InfoBlock(icon: Icons.error_outline_rounded, title: 'ev.ex.mistakes'.tr(), text: mistakes.join('\n'), color: EvenlyColors.danger),
          if (!e.physioNote.isEmpty)
            _InfoBlock(icon: Icons.medical_information_outlined, title: 'ev.ex.physio'.tr(), text: e.physioNote.of(lang), color: EvenlyColors.coach),
          if (easier != null || harder != null) ...[
            const SizedBox(height: 14),
            Text('ev.ex.variations'.tr(), style: EvenlyText.heading),
            const SizedBox(height: 6),
            if (easier != null) ExerciseTile(exercise: easier, note: 'ev.ex.easier'.tr()),
            if (harder != null) ExerciseTile(exercise: harder, note: 'ev.ex.harder'.tr()),
          ],
          const SizedBox(height: 18),
          Text('ev.ex.safety'.tr(), style: EvenlyText.small),
          if (kDebugMode && !e.reviewed) ...[
            const SizedBox(height: 8),
            Text('ev.ex.draft'.tr(), style: EvenlyText.small.copyWith(color: EvenlyColors.breath)),
          ],
        ],
      ),
    );
  }
}

class _InfoBlock extends StatelessWidget {
  final IconData icon;
  final String title;
  final String text;
  final Color color;
  const _InfoBlock({required this.icon, required this.title, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    if (text.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: EvCard(
        padding: const EdgeInsets.all(14),
        radius: EvenlySpace.radiusTile,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: EvenlyText.caption.copyWith(color: color, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text(text, style: EvenlyText.body),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CameraStatusCard extends StatelessWidget {
  final Exercise exercise;
  const _CameraStatusCard({required this.exercise});

  @override
  Widget build(BuildContext context) {
    final support = coachSupportOf(exercise);
    final tag = coachTagOf(exercise);
    final color = tag?.$2 ?? EvenlyColors.textMuted;
    final measures = coachMeasureLabels(exercise);
    final validated = exercise.camera.status == CameraStatus.validated;
    return EvCard(
      color: EvenlyColors.coach.withValues(alpha: 0.07),
      borderColor: color.withValues(alpha: 0.35),
      padding: const EdgeInsets.all(14),
      radius: EvenlySpace.radiusTile,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.center_focus_weak_rounded, color: color, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('ev.coach.name'.tr(), style: EvenlyText.caption.copyWith(color: EvenlyColors.coach, fontWeight: FontWeight.w800)),
                if (tag != null) ...[
                  const SizedBox(height: 4),
                  EvTag(tag.$1, color: color),
                ],
                const SizedBox(height: 6),
                Text(
                  validated ? 'ev.camera.validatedDesc'.tr() : 'ev.coach.measuresTitle'.tr(),
                  style: EvenlyText.small.copyWith(color: EvenlyColors.textBody),
                ),
                if (support == CoachSupport.available)
                  for (final m in measures)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text('• $m', style: EvenlyText.small.copyWith(color: EvenlyColors.textBody)),
                    ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
