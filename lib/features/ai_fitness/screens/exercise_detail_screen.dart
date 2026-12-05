import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../../constants/app_spacing.dart';
import '../../../constants/app_typography.dart';
import '../models/fitness_exercise.dart';
import '../widgets/shared/body_scaffold.dart';
import '../widgets/shared/body_button.dart';
import '../widgets/shared/body_sticky_bottom_action.dart';
import '../widgets/shared/body_badge.dart';
import 'active_exercise_screen.dart';

/// Beden Modu — Egzersiz Detay Ekranı (MVP Phase 2A)
class ExerciseDetailScreen extends StatelessWidget {
  final FitnessExercise exercise;
  final String? sourceProgramName;

  const ExerciseDetailScreen({
    super.key,
    required this.exercise,
    this.sourceProgramName,
  });

  @override
  Widget build(BuildContext context) {
    return BodyScaffold(
      appBar: _buildAppBar(context),
      bottomNavigationBar: BodyStickyBottomAction(
        child: BodyButton(
          text: 'Start Guided Exercise',
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ActiveExerciseScreen(
                  exercise: exercise,
                  exerciseIndex: 0,
                  totalExercises: 1,
                  programName: sourceProgramName ?? 'Single Exercise',
                  onExerciseComplete: () => Navigator.pop(context),
                ),
              ),
            );
          },
        ),
      ),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppSpacing.medium),
            
            // ─── HERO CARD ──────────────────────────────────────────
            _HeroCard(exercise: exercise),
            
            const SizedBox(height: BodySpacing.sectionGap),

            // ─── WHY THIS EXERCISE ──────────────────────────────────
            _InfoSection(
              icon: Icons.lightbulb_outline,
              title: 'Why this exercise',
              content: _getWhyItWorksText(),
            ),

            const SizedBox(height: BodySpacing.sectionGap),

            // ─── HOW TO DO IT ───────────────────────────────────────
            _ListSection(
              title: 'How to do it',
              items: _getHowToDoItItems(),
            ),

            const SizedBox(height: BodySpacing.sectionGap),

            // ─── COMMON MISTAKES ────────────────────────────────────
            _ListSection(
              title: 'Common mistakes',
              items: _getCommonMistakesItems(),
            ),

            const SizedBox(height: BodySpacing.sectionGap),

            // ─── PHONE POSITIONING ──────────────────────────────────
            _PhonePositioningSection(),

            const SizedBox(height: BodySpacing.sectionGap),

            // ─── USED IN PROGRAMS ───────────────────────────────────
            if (sourceProgramName != null || exercise.id == 'chin_tuck')
              _UsedInProgramSection(
                programName: sourceProgramName ?? 'Posture Reset',
              ),

            const SizedBox(height: BodySpacing.sectionGap),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      leading: IconButton(
        icon: const Icon(Icons.chevron_left, color: BodyColors.textPrimary, size: 28),
        onPressed: () => Navigator.pop(context),
      ),
      title: Text(
        exercise.name,
        style: AppTypography.titleLarge.copyWith(
          color: BodyColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_none, color: BodyColors.textSecondary),
          onPressed: () {},
        ),
      ],
    );
  }

  // MVP Content Mocks (in a real app, this would come from the model or CMS)
  String _getWhyItWorksText() {
    if (exercise.id == 'chin_tuck') {
      return 'Helps you notice head and neck alignment.\nSupports a more balanced posture after long screen time.';
    }
    return exercise.description;
  }

  List<String> _getHowToDoItItems() {
    if (exercise.id == 'chin_tuck') {
      return [
        'Sit or stand tall',
        'Gently draw your chin backward',
        'Keep your gaze level',
        'Hold briefly, then relax',
      ];
    }
    return ['Follow the guided instructions on the next screen.'];
  }

  List<String> _getCommonMistakesItems() {
    if (exercise.id == 'chin_tuck') {
      return [
        'Lifting the chin upward',
        'Tensing the shoulders',
        'Moving too fast',
      ];
    }
    return ['Rushing through the movement', 'Holding your breath'];
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// LOCAL WIDGETS
// ─────────────────────────────────────────────────────────────────────────────

class _HeroCard extends StatelessWidget {
  final FitnessExercise exercise;

  const _HeroCard({required this.exercise});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 200,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.5),
            blurRadius: 28,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: const Color(0xFFC4956A).withValues(alpha: 0.04),
            blurRadius: 40,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Base warm gradient
          Positioned.fill(
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF1E1A17),
                    Color(0xFF2A2420),
                    Color(0xFF352D27),
                  ],
                ),
              ),
            ),
          ),
          // Ambient warm glow right side (image placeholder area)
          Positioned(
            right: -20,
            top: -30,
            bottom: -30,
            width: 200,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 0.9,
                  colors: [
                    const Color(0xFFC4956A).withValues(alpha: 0.12),
                    const Color(0xFF6B5040).withValues(alpha: 0.06),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
            ),
          ),
          // Ambient exercise silhouette placeholder
          Positioned(
            right: 24,
            bottom: 16,
            child: Icon(
              Icons.accessibility_new_rounded,
              size: 100,
              color: const Color(0xFFC4956A).withValues(alpha: 0.07),
            ),
          ),
          // Top edge highlight
          Positioned(
            top: 0, left: 0, right: 0, height: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    Colors.white.withValues(alpha: 0.06),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          // Content
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 22, 24, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exercise.name,
                  style: AppTypography.displayMedium.copyWith(
                    color: const Color(0xFFF2EDE8),
                    fontWeight: FontWeight.w700,
                    fontSize: 26,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFC4956A).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFC4956A).withValues(alpha: 0.08)),
                  ),
                  child: Text(
                    exercise.muscleGroup,
                    style: AppTypography.labelMedium.copyWith(
                      color: const Color(0xFFC4956A).withValues(alpha: 0.8),
                      fontSize: 12,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
                const Spacer(),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2A2420),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: const Color(0xFF3A2F28).withValues(alpha: 0.6),
                        ),
                      ),
                      child: Text(
                        _getDifficultyText(exercise.difficulty),
                        style: AppTypography.labelMedium.copyWith(
                          color: const Color(0xFFF2EDE8).withValues(alpha: 0.75),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '${exercise.durationLabel} • 3 sec hold',
                      style: AppTypography.bodyMedium.copyWith(
                        color: BodyColors.textSecondary.withValues(alpha: 0.55),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getDifficultyText(DifficultyLevel level) {
    switch (level) {
      case DifficultyLevel.beginner: return 'Beginner';
      case DifficultyLevel.intermediate: return 'Intermediate';
      case DifficultyLevel.advanced: return 'Advanced';
    }
  }
}

class _InfoSection extends StatelessWidget {
  final IconData icon;
  final String title;
  final String content;

  const _InfoSection({
    required this.icon,
    required this.title,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF1E1A17), Color(0xFF1A1714)],
                ),
              ),
            ),
          ),
          Positioned(
            top: 0, left: 0, right: 0, height: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    Colors.white.withValues(alpha: 0.05),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFC4956A).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFC4956A).withValues(alpha: 0.08)),
                      ),
                      child: Icon(icon, color: const Color(0xFFC4956A).withValues(alpha: 0.7), size: 18),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      title,
                      style: AppTypography.titleMedium.copyWith(
                        color: const Color(0xFFF2EDE8),
                        fontWeight: FontWeight.w700,
                        fontSize: 17,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  content,
                  style: AppTypography.bodyMedium.copyWith(
                    color: BodyColors.textSecondary.withValues(alpha: 0.65),
                    height: 1.6,
                    fontSize: 14,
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

class _ListSection extends StatelessWidget {
  final String title;
  final List<String> items;

  const _ListSection({
    required this.title,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTypography.titleMedium.copyWith(
            color: const Color(0xFFF2EDE8),
            fontWeight: FontWeight.w700,
            fontSize: 17,
          ),
        ),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.35),
                blurRadius: 16,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF1E1A17), Color(0xFF1A1714)],
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 0, left: 0, right: 0, height: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        Colors.white.withValues(alpha: 0.05),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: items.map((item) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Icon(Icons.check, color: const Color(0xFFC4956A).withValues(alpha: 0.6), size: 16),
                        ),
                        const SizedBox(width: AppSpacing.small),
                        Expanded(
                          child: Text(
                            item,
                            style: AppTypography.bodyMedium.copyWith(
                              color: BodyColors.textSecondary.withValues(alpha: 0.65),
                              height: 1.55,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )).toList(),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PhonePositioningSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF1E1A17), Color(0xFF1A1714)],
                ),
              ),
            ),
          ),
          Positioned(
            top: 0, left: 0, right: 0, height: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    Colors.white.withValues(alpha: 0.05),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2A2420),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFF3A2F28).withValues(alpha: 0.5)),
                      ),
                      child: Icon(Icons.phone_android, color: const Color(0xFFC4956A).withValues(alpha: 0.6), size: 18),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Phone Positioning',
                      style: AppTypography.titleMedium.copyWith(
                        color: const Color(0xFFF2EDE8),
                        fontWeight: FontWeight.w700,
                        fontSize: 17,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          _buildCheckItem('Side view works best'),
                          _buildCheckItem('Keep head, neck, and shoulders visible'),
                          _buildCheckItem('Place phone at upper-body height'),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2A2420),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: const Color(0xFF3A2F28).withValues(alpha: 0.5),
                        ),
                      ),
                      child: Icon(
                        Icons.person,
                        color: const Color(0xFFC4956A).withValues(alpha: 0.15),
                        size: 40,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 2),
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: const Color(0xFFC4956A).withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.check, color: const Color(0xFFC4956A).withValues(alpha: 0.7), size: 12),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: AppTypography.bodySmall.copyWith(
                color: BodyColors.textSecondary.withValues(alpha: 0.65),
                height: 1.5,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _UsedInProgramSection extends StatelessWidget {
  final String programName;

  const _UsedInProgramSection({required this.programName});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF1E1A17), Color(0xFF1A1714)],
                ),
              ),
            ),
          ),
          Positioned(
            top: 0, left: 0, right: 0, height: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.transparent,
                    Colors.white.withValues(alpha: 0.05),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2A2420),
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFF3A2F28).withValues(alpha: 0.5)),
                  ),
                  child: Icon(Icons.layers, color: const Color(0xFFC4956A).withValues(alpha: 0.6), size: 20),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Used in Programs',
                        style: AppTypography.labelMedium.copyWith(
                          color: BodyColors.textSecondary.withValues(alpha: 0.5),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        programName,
                        style: AppTypography.titleSmall.copyWith(
                          color: const Color(0xFFF2EDE8),
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: BodyColors.textSecondary.withValues(alpha: 0.3),
                  size: 20,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
