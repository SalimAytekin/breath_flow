import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../../constants/app_spacing.dart';
import '../../../constants/app_typography.dart';
import '../models/fitness_exercise.dart';
import '../widgets/shared/body_scaffold.dart';
import 'program_session_screen.dart';

/// Program Detail Screen — Confidence / pre-session screen.
/// Shows full program info: who it's for, what you'll get, exercise lineup,
/// session structure, what you need, safety note, AI support block.
class AIProgramDetailScreen extends StatelessWidget {
  final FitnessProgram program;
  const AIProgramDetailScreen({super.key, required this.program});

  // ─── COLORS ────────────────────────────────────────────────────
  static const _textPrimary = Color(0xFFF2EDE8);
  static const _textSecondary = Color(0xFF9999AA);
  static const _warmAccent = Color(0xFFC4956A);
  static const _cardBase = Color(0xFF1C1A1F);
  static const _cardBorder = Color(0xFF2E2A35);

  @override
  Widget build(BuildContext context) {
    final hasAi = program.exercises.any((e) => e.isAiEnabled);
    final aiExercises =
        program.exercises.where((e) => e.isAiEnabled).toList();

    return BodyScaffold(
      child: Stack(
        children: [
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // ─── HEADER ──────────────────────────────────────
              SliverToBoxAdapter(child: _buildHeader(context, hasAi)),

              // ─── WHY IT WORKS ────────────────────────────────
              _sectionLabel('WHY IT WORKS'),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.pageHorizontal),
                  child: _WhyItWorksCard(text: program.whyItWorks),
                ),
              ),

              // ─── WHO IT'S FOR ────────────────────────────────
              _sectionLabel('WHO IT\'S FOR'),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.pageHorizontal),
                  child: _InfoCard(
                    icon: Icons.people_outline_rounded,
                    items: _buildWhoItsFor(),
                  ),
                ),
              ),

              // ─── WHAT YOU'LL GET ─────────────────────────────
              _sectionLabel('WHAT YOU\'LL GET'),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.pageHorizontal),
                  child: _InfoCard(
                    icon: Icons.emoji_events_outlined,
                    items: _buildWhatYoullGet(),
                    accentColor: BodyColors.accentPrimary,
                  ),
                ),
              ),

              // ─── EXERCISE LINEUP ─────────────────────────────
              _sectionLabel('EXERCISE LINEUP'),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (_, i) => _ExerciseRow(
                    exercise: program.exercises[i],
                    index: i,
                  ),
                  childCount: program.exercises.length,
                ),
              ),

              // ─── SESSION STRUCTURE ───────────────────────────
              _sectionLabel('SESSION STRUCTURE'),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.pageHorizontal),
                  child: _SessionStructureCard(program: program),
                ),
              ),

              // ─── WHAT YOU NEED ───────────────────────────────
              _sectionLabel('WHAT YOU NEED'),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.pageHorizontal),
                  child: _InfoCard(
                    icon: Icons.inventory_2_outlined,
                    items: _buildWhatYouNeed(),
                  ),
                ),
              ),

              // ─── SAFETY NOTE ─────────────────────────────────
              _sectionLabel('SAFETY NOTE'),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.pageHorizontal),
                  child: _SafetyCard(),
                ),
              ),

              // ─── AI SUPPORT ──────────────────────────────────
              if (hasAi) ...[
                _sectionLabel('AI SUPPORT'),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.pageHorizontal),
                    child: _AiSupportCard(aiExercises: aiExercises),
                  ),
                ),
              ],

              // Bottom padding for sticky button
              SliverToBoxAdapter(
                child: SizedBox(
                    height: 100 + MediaQuery.of(context).padding.bottom),
              ),
            ],
          ),

          // ─── STICKY START BUTTON ───────────────────────────
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: _buildStartButton(context),
          ),
        ],
      ),
    );
  }

  // ─── HEADER ─────────────────────────────────────────────────────
  Widget _buildHeader(BuildContext context, bool hasAi) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          AppSpacing.pageHorizontal,
          MediaQuery.of(context).padding.top + 16,
          AppSpacing.pageHorizontal,
          BodySpacing.sectionGap),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Back button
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
                  color: _textPrimary, size: 17),
            ),
          ),

          const SizedBox(height: 24),

          // Badges row
          Row(
            children: [
              _badge(program.categoryLabel, BodyColors.accentPrimary),
              const SizedBox(width: 8),
              _badge(program.difficultyLabel, _warmAccent),
              if (hasAi) ...[
                const SizedBox(width: 8),
                _badge('AI Supported', BodyColors.categoryFormControl),
              ],
            ],
          ),

          const SizedBox(height: 16),

          // Title
          Text(
            program.name,
            style: AppTypography.displayLarge.copyWith(
              color: _textPrimary,
              fontWeight: FontWeight.w800,
              fontSize: 30,
              height: 1.1,
              letterSpacing: -0.5,
            ),
          ),

          const SizedBox(height: 10),

          // Promise / description
          Text(
            program.description,
            style: AppTypography.bodyMedium.copyWith(
              color: _textSecondary.withOpacity(0.7),
              fontSize: 15,
              height: 1.55,
            ),
          ),

          const SizedBox(height: 20),

          // Meta chips row
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _metaChip(Icons.timer_outlined, program.totalDuration),
              _metaChip(Icons.repeat_rounded,
                  '${program.exerciseCount} exercises'),
              if (program.weekCount > 0)
                _metaChip(Icons.calendar_today_outlined,
                    '${program.weekCount} weeks'),
            ],
          ),
        ],
      ),
    );
  }

  // ─── SECTION LABEL SLIVER ───────────────────────────────────────
  SliverToBoxAdapter _sectionLabel(String text) => SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageHorizontal, BodySpacing.sectionGap,
              AppSpacing.pageHorizontal, BodySpacing.sectionLabelGap),
          child: Text(
            text,
            style: AppTypography.labelSmall.copyWith(
              color: _warmAccent.withOpacity(0.5),
              fontWeight: FontWeight.w700,
              letterSpacing: BodySpacing.labelLetterSpacing,
              fontSize: 10,
            ),
          ),
        ),
      );

  // ─── BADGE ──────────────────────────────────────────────────────
  Widget _badge(String label, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Text(
          label,
          style: AppTypography.labelSmall.copyWith(
            color: color.withOpacity(0.9),
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
      );

  // ─── META CHIP ──────────────────────────────────────────────────
  Widget _metaChip(IconData icon, String label) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: _cardBase,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
          border: Border.all(color: _cardBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: _textSecondary.withOpacity(0.5), size: 14),
            const SizedBox(width: 6),
            Text(label,
                style: AppTypography.labelMedium.copyWith(
                  color: _textPrimary.withOpacity(0.7),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                )),
          ],
        ),
      );

  // ─── STICKY START BUTTON ────────────────────────────────────────
  Widget _buildStartButton(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(AppSpacing.pageHorizontal, 14,
          AppSpacing.pageHorizontal, 14 + MediaQuery.of(context).padding.bottom),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            BodyColors.background.withOpacity(0.0),
            BodyColors.background.withOpacity(0.9),
            BodyColors.background,
          ],
          stops: const [0.0, 0.3, 1.0],
        ),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 56,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: BodyGradients.primaryButton,
            borderRadius: BorderRadius.circular(AppSpacing.radiusXLarge),
            boxShadow: [
              BoxShadow(
                color: BodyColors.accentShadow,
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(AppSpacing.radiusXLarge),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProgramSessionScreen(program: program),
                  ),
                );
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.play_arrow_rounded,
                      size: 22, color: _textPrimary),
                  const SizedBox(width: 8),
                  Text(
                    'Start Program',
                    style: AppTypography.buttonText.copyWith(
                      color: _textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      letterSpacing: 0.3,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ─── DYNAMIC CONTENT ────────────────────────────────────────────
  List<String> _buildWhoItsFor() {
    switch (program.category) {
      case FitnessCategory.fatBurn:
        return program.difficulty == DifficultyLevel.beginner
            ? ['Beginners starting home exercise', 'Users wanting safe guidance without equipment', 'Anyone building a consistent movement habit']
            : ['Regular exercisers', 'Those looking to increase cardio capacity', 'People aiming for maximum calorie burn in short time'];
      case FitnessCategory.muscle:
        return program.difficulty == DifficultyLevel.beginner
            ? ['Beginners to muscle building', 'Those wanting to train with bodyweight', 'People building a strong foundation']
            : ['Intermediate to advanced trainers', 'Users targeting specific muscle groups', 'Those looking to peak their strength and endurance'];
      case FitnessCategory.posture:
        return ['Desk workers', 'People who want to build posture awareness', 'Anyone wanting to stand taller and move more freely'];
    }
  }

  List<String> _buildWhatYoullGet() {
    switch (program.category) {
      case FitnessCategory.fatBurn:
        return ['Increased metabolic rate', 'A leaner and fitter body', 'Noticeable boost in daily energy levels'];
      case FitnessCategory.muscle:
        return ['Stronger and more defined muscles', 'Metabolic support and recovery', 'Functional strength that translates to daily life'];
      case FitnessCategory.posture:
        return ['Better posture awareness', 'A taller and more confident posture', 'More mobility in your neck, shoulders and back'];
    }
  }

  List<String> _buildWhatYouNeed() {
    final hasFloor = program.exercises.any((e) =>
        ['cat_cow', 'bird_dog', 'plank', 'glute_bridge', 'dead_bug', 'kneeling_plank'].contains(e.id));
    final hasChair = program.exercises.any((e) =>
        ['sit_to_stand', 'chair_dip'].contains(e.id));
    final hasWall = program.exercises.any((e) =>
        ['wall_angels', 'wall_push_up', 'wall_sit'].contains(e.id));
    final items = <String>[];
    if (hasFloor) items.add('Exercise mat (optional)');
    if (hasChair) items.add('Chair');
    if (hasWall)  items.add('A flat wall');
    if (items.isEmpty) items.add('No equipment needed — just your bodyweight');
    return items;
  }
}

// ═══════════════════════════════════════════════════════════════════
// PRIVATE WIDGETS
// ═══════════════════════════════════════════════════════════════════

class _WhyItWorksCard extends StatelessWidget {
  final String text;
  const _WhyItWorksCard({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: BodySpacing.cardPadding,
      decoration: BoxDecoration(
        color: const Color(0xFF1C1A1F),
        borderRadius: BorderRadius.circular(AppSpacing.radiusXLarge),
        border: Border.all(color: const Color(0xFFC4956A).withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFC4956A).withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lightbulb_outline_rounded,
              color: const Color(0xFFC4956A).withOpacity(0.8), size: 24),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              text,
              style: AppTypography.bodyMedium.copyWith(
                color: const Color(0xFFF2EDE8).withOpacity(0.8),
                fontSize: 15,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Generic info card — bullet list with icon header
class _InfoCard extends StatelessWidget {
  final IconData icon;
  final List<String> items;
  final Color accentColor;

  const _InfoCard({
    required this.icon,
    required this.items,
    this.accentColor = BodyColors.textSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: BodySpacing.cardPadding,
      decoration: BoxDecoration(
        color: const Color(0xFF1C1A1F),
        borderRadius: BorderRadius.circular(AppSpacing.radiusXLarge),
        border: Border.all(color: const Color(0xFF2E2A35)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: items.map((item) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.check_rounded,
                    size: 16, color: accentColor.withOpacity(0.7)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    item,
                    style: AppTypography.bodyMedium.copyWith(
                      color: const Color(0xFFF2EDE8).withOpacity(0.7),
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// Exercise row in the lineup
class _ExerciseRow extends StatelessWidget {
  final FitnessExercise exercise;
  final int index;
  const _ExerciseRow({required this.exercise, required this.index});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(
          AppSpacing.pageHorizontal, 0, AppSpacing.pageHorizontal, 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1A1F),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
        border: Border.all(color: const Color(0xFF2E2A35)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          // Number circle
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: BodyColors.surfaceOverlay,
              shape: BoxShape.circle,
              border: Border.all(color: BodyColors.mutedBorder),
            ),
            child: Center(
              child: Text(
                '${index + 1}',
                style: AppTypography.labelMedium.copyWith(
                  color: const Color(0xFFF2EDE8).withOpacity(0.6),
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Icon
          Text(exercise.icon, style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 10),

          // Name + duration
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exercise.name,
                  style: AppTypography.titleSmall.copyWith(
                    color: const Color(0xFFF2EDE8),
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  exercise.durationLabel,
                  style: AppTypography.bodySmall.copyWith(
                    color: const Color(0xFF9999AA).withOpacity(0.5),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          // AI badge
          if (exercise.isAiEnabled)
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: BodyColors.categoryFormControl.withOpacity(0.12),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                    color: BodyColors.categoryFormControl.withOpacity(0.2)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.auto_awesome,
                      size: 11,
                      color: BodyColors.categoryFormControl.withOpacity(0.85)),
                  const SizedBox(width: 4),
                  Text(
                    'AI',
                    style: AppTypography.labelSmall.copyWith(
                      color:
                          BodyColors.categoryFormControl.withOpacity(0.85),
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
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

/// Session structure card
class _SessionStructureCard extends StatelessWidget {
  final FitnessProgram program;
  const _SessionStructureCard({required this.program});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: BodySpacing.cardPadding,
      decoration: BoxDecoration(
        color: const Color(0xFF1C1A1F),
        borderRadius: BorderRadius.circular(AppSpacing.radiusXLarge),
        border: Border.all(color: const Color(0xFF2E2A35)),
      ),
      child: Column(
        children: [
          _structureRow(Icons.timer_outlined, 'Duration',
              program.totalDuration),
          const SizedBox(height: 12),
          _structureRow(Icons.fitness_center_outlined, 'Exercises',
              '${program.exerciseCount} movements'),
          const SizedBox(height: 12),
          _structureRow(Icons.trending_up_rounded, 'Level',
              program.difficultyLabel),
          if (program.weekCount > 0) ...[
            const SizedBox(height: 12),
            _structureRow(Icons.calendar_today_outlined, 'Plan',
                '${program.weekCount} weeks'),
          ],
          const SizedBox(height: 12),
          _structureRow(Icons.pause_circle_outline_rounded, 'Rest',
              '20 sec between exercises'),
        ],
      ),
    );
  }

  Widget _structureRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon,
            size: 16, color: BodyColors.accentPrimary.withOpacity(0.6)),
        const SizedBox(width: 12),
        Text(
          label,
          style: AppTypography.bodyMedium.copyWith(
            color: const Color(0xFF9999AA).withOpacity(0.6),
            fontSize: 13,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: AppTypography.labelMedium.copyWith(
            color: const Color(0xFFF2EDE8).withOpacity(0.8),
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

/// Safety note card
class _SafetyCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final items = [
      'Move with control — not speed',
      'Reduce range if discomfort appears',
      'Quality first, every rep',
    ];

    return Container(
      padding: BodySpacing.cardPadding,
      decoration: BoxDecoration(
        color: BodyColors.warning.withOpacity(0.04),
        borderRadius: BorderRadius.circular(AppSpacing.radiusXLarge),
        border: Border.all(color: BodyColors.warning.withOpacity(0.15)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.shield_outlined,
              size: 20, color: BodyColors.warning.withOpacity(0.6)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: items
                  .map((item) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          item,
                          style: AppTypography.bodyMedium.copyWith(
                            color:
                                const Color(0xFFF2EDE8).withOpacity(0.65),
                            fontSize: 13,
                            height: 1.5,
                          ),
                        ),
                      ))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

/// AI support card
class _AiSupportCard extends StatelessWidget {
  final List<FitnessExercise> aiExercises;
  const _AiSupportCard({required this.aiExercises});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: BodySpacing.cardPadding,
      decoration: BoxDecoration(
        color: BodyColors.categoryFormControl.withOpacity(0.05),
        borderRadius: BorderRadius.circular(AppSpacing.radiusXLarge),
        border:
            Border.all(color: BodyColors.categoryFormControl.withOpacity(0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome,
                  size: 18,
                  color: BodyColors.categoryFormControl.withOpacity(0.7)),
              const SizedBox(width: 10),
              Text(
                'Includes Form Check',
                style: AppTypography.titleSmall.copyWith(
                  color: const Color(0xFFF2EDE8).withOpacity(0.85),
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: BodyColors.warning.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'BETA',
                  style: AppTypography.labelSmall.copyWith(
                    color: BodyColors.warning.withOpacity(0.85),
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            'Camera-supported real-time form guidance for selected exercises in this program.',
            style: AppTypography.bodySmall.copyWith(
              color: const Color(0xFF9999AA).withOpacity(0.6),
              fontSize: 13,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          ...aiExercises.map((e) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Icon(Icons.check_circle_outline_rounded,
                        size: 16,
                        color: BodyColors.categoryFormControl
                            .withOpacity(0.6)),
                    const SizedBox(width: 10),
                    Text(
                      e.name,
                      style: AppTypography.bodyMedium.copyWith(
                        color: const Color(0xFFF2EDE8).withOpacity(0.75),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}
