import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../../constants/app_spacing.dart';
import '../../../constants/app_typography.dart';
import '../data/fitness_content.dart';
import '../widgets/shared/body_scaffold.dart';
import 'ai_program_detail_screen.dart';
import 'rest_timer_screen.dart';
import 'ai_workout_summary_screen.dart';
import 'form_check_entry_screen.dart';
import 'program_session_screen.dart';
import 'active_exercise_screen.dart';

/// DEV TEST SCREEN — Tüm Body Phase 2 ekranlarını tek yerden test etmek için.
/// Production'da kullanılmaz, sadece geliştirme/test amaçlı.
/// Herhangi bir yerden şu şekilde aç:
///   Navigator.push(context, MaterialPageRoute(builder: (_) => const BodyScreensDevTest()));
class BodyScreensDevTest extends StatelessWidget {
  const BodyScreensDevTest({super.key});

  @override
  Widget build(BuildContext context) {
    return BodyScaffold(
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.pageHorizontal),
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: BodyColors.surfaceHigh,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
                    border: Border.all(color: BodyColors.mutedBorder),
                  ),
                  child: const Icon(Icons.arrow_back_ios_new_rounded,
                      color: Color(0xFFF2EDE8), size: 17),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Body Phase 2\nDev Test',
                style: AppTypography.displayLarge.copyWith(
                  color: const Color(0xFFF2EDE8),
                  fontWeight: FontWeight.w800,
                  fontSize: 28,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '4 ekranı buradan test edebilirsin.',
                style: AppTypography.bodyMedium.copyWith(
                  color: const Color(0xFF9999AA).withValues(alpha: 0.6),
                ),
              ),
              const SizedBox(height: 32),

              // ─── SCREEN BUTTONS ──────────────────────────────
              // ─── FULL FLOW ──────────────────────────────────
              _DevButton(
                number: '★',
                title: 'Full Session Flow',
                subtitle: 'Posture Reset — Countdown → 5 egzersiz → Rest → Özet',
                color: BodyColors.accentPrimary,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProgramSessionScreen(
                        program: FitnessContent.deskWorkerReset),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              _DevButton(
                number: '★',
                title: 'Full Session (Strength)',
                subtitle: 'Foundation Strength — AI egzersizli',
                color: BodyColors.categoryStrength,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProgramSessionScreen(
                        program: FitnessContent.fullBodyMuscle),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              Text(
                'TEK EKRAN TESTLERİ',
                style: AppTypography.labelSmall.copyWith(
                  color: BodyColors.textSecondary.withValues(alpha: 0.35),
                  fontSize: 10,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),

              _DevButton(
                number: '1',
                title: 'Program Detail',
                subtitle: 'Foundation Strength programı',
                color: BodyColors.categoryStrength,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AIProgramDetailScreen(
                        program: FitnessContent.fullBodyMuscle),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              _DevButton(
                number: '2',
                title: 'Active Exercise',
                subtitle: 'Chin Tuck — 10 tekrar (rep-based)',
                color: BodyColors.categoryPosture,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ActiveExerciseScreen(
                      exercise: FitnessContent.chinTuck,
                      exerciseIndex: 0,
                      totalExercises: 1,
                      programName: 'Dev Test',
                      onExerciseComplete: () => Navigator.pop(context),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              _DevButton(
                number: '3',
                title: 'Active Exercise (Timer)',
                subtitle: 'Cat Cow — 60sn (time-based)',
                color: BodyColors.categoryMobility,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ActiveExerciseScreen(
                      exercise: FitnessContent.catCow,
                      exerciseIndex: 2,
                      totalExercises: 5,
                      programName: 'Dev Test',
                      onExerciseComplete: () => Navigator.pop(context),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              _DevButton(
                number: '4',
                title: 'Rest Timer',
                subtitle: 'Aralar arası geri sayım, 20sn',
                color: BodyColors.categoryMobility,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => RestTimerScreen(
                      programName: 'Posture Reset',
                      currentExerciseIndex: 3,
                      totalExercises: 5,
                      completedExerciseName: 'Wall Angels',
                      nextExerciseName: 'Cat-Cow',
                      nextExerciseStructure: '60 sn',
                      restSeconds: 20,
                      onRestComplete: () => Navigator.pop(context),
                      onSkipRest: () => Navigator.pop(context),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              _DevButton(
                number: '5',
                title: 'Session Summary',
                subtitle: 'Posture Reset tamamlanmış',
                color: BodyColors.categoryPosture,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AIWorkoutSummaryScreen(
                      program: FitnessContent.deskWorkerReset,
                      durationLabel: '6 min 23s',
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              _DevButton(
                number: '6',
                title: 'Form Check Entry',
                subtitle: 'Sit-to-Stand & Wall Push-Up beta',
                color: BodyColors.categoryFormControl,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const FormCheckEntryScreen(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DevButton extends StatelessWidget {
  final String number;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _DevButton({
    required this.number,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(AppSpacing.radiusXLarge),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  number,
                  style: AppTypography.labelLarge.copyWith(
                    color: color,
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTypography.titleSmall.copyWith(
                      color: const Color(0xFFF2EDE8),
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: AppTypography.bodySmall.copyWith(
                      color: const Color(0xFF9999AA).withValues(alpha: 0.55),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded,
                size: 20, color: color.withValues(alpha: 0.5)),
          ],
        ),
      ),
    );
  }
}
