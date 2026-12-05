import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../../constants/app_spacing.dart';
import '../../../constants/app_typography.dart';
import '../models/fitness_exercise.dart';
import '../widgets/shared/body_scaffold.dart';
import 'form_check_entry_screen.dart';

/// Session Summary Screen — Calm completion screen.
/// Shows after a program session: success header, stats, completed exercises,
/// next-step recommendation, and action buttons.
class AIWorkoutSummaryScreen extends StatefulWidget {
  final FitnessProgram program;
  final int? completedCount;
  final String? durationLabel;
  final bool formCheckUsed;

  const AIWorkoutSummaryScreen({
    super.key,
    required this.program,
    this.completedCount,
    this.durationLabel,
    this.formCheckUsed = false,
  });

  @override
  State<AIWorkoutSummaryScreen> createState() =>
      _AIWorkoutSummaryScreenState();
}

class _AIWorkoutSummaryScreenState extends State<AIWorkoutSummaryScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  // ─── COLORS ────────────────────────────────────────────────────
  static const _textPrimary = Color(0xFFF2EDE8);
  static const _textSecondary = Color(0xFF9999AA);
  static const _warmAccent = Color(0xFFC4956A);
  static const _cardBase = Color(0xFF1C1A1F);
  static const _cardBorder = Color(0xFF2E2A35);

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeOut,
    );
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) _fadeController.forward();
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  int get _completedCount =>
      widget.completedCount ?? widget.program.exerciseCount;
  String get _duration => widget.durationLabel ?? widget.program.totalDuration;

  @override
  Widget build(BuildContext context) {
    return BodyScaffold(
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: SizedBox(height: MediaQuery.of(context).padding.top + 32),
            ),

            // ─── COMPLETION HEADER ────────────────────────────
            SliverToBoxAdapter(child: _buildCompletionHeader()),

            const SliverToBoxAdapter(child: SizedBox(height: 28)),

            // ─── MAIN SUCCESS CARD ────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.pageHorizontal),
                child: _buildSuccessCard(),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 24)),

            // ─── STAT ROW ─────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.pageHorizontal),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total Time',
                      style: AppTypography.titleSmall.copyWith(
                        color: _textPrimary.withOpacity(0.8),
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildStatRow(),
                  ],
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 28)),

            // ─── COMPLETED EXERCISES ──────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.pageHorizontal),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'What you completed',
                      style: AppTypography.titleSmall.copyWith(
                        color: _textPrimary.withOpacity(0.8),
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildExerciseList(),
                  ],
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 24)),

            // ─── NEXT STEP RECOMMENDATION ─────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.pageHorizontal),
                child: _buildRecommendation(),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 28)),

            // ─── ACTION BUTTONS ───────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.pageHorizontal),
                child: _buildActions(context),
              ),
            ),

            SliverToBoxAdapter(
              child: SizedBox(
                  height: MediaQuery.of(context).padding.bottom + 32),
            ),
          ],
        ),
      ),
    );
  }

  // ─── COMPLETION HEADER ──────────────────────────────────────────
  Widget _buildCompletionHeader() {
    return Column(
      children: [
        // Checkmark circle
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: BodyColors.accentPrimary.withOpacity(0.1),
            border:
                Border.all(color: BodyColors.accentPrimary.withOpacity(0.3)),
          ),
          child: Icon(Icons.check_rounded,
              size: 32, color: BodyColors.accentPrimary.withOpacity(0.8)),
        ),
        const SizedBox(height: 20),
        Text(
          'Session Complete',
          style: AppTypography.displayMedium.copyWith(
            color: _textPrimary,
            fontWeight: FontWeight.w800,
            fontSize: 28,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Nice work — you moved with control today.',
          style: AppTypography.bodyMedium.copyWith(
            color: _textSecondary.withOpacity(0.6),
            fontSize: 14,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  // ─── SUCCESS CARD ───────────────────────────────────────────────
  Widget _buildSuccessCard() {
    return Container(
      padding: BodySpacing.cardPadding,
      decoration: BoxDecoration(
        color: _cardBase,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXLarge),
        border: Border.all(color: _cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            widget.program.name,
            style: AppTypography.headlineLarge.copyWith(
              color: _textPrimary,
              fontWeight: FontWeight.w800,
              fontSize: 22,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.timer_outlined,
                  size: 14, color: _textSecondary.withOpacity(0.5)),
              const SizedBox(width: 5),
              Text(
                '$_duration completed',
                style: AppTypography.bodySmall.copyWith(
                  color: _textSecondary.withOpacity(0.7),
                  fontSize: 13,
                ),
              ),
              const SizedBox(width: 16),
              Icon(Icons.check_circle_outline_rounded,
                  size: 14, color: _textSecondary.withOpacity(0.5)),
              const SizedBox(width: 5),
              Text(
                '$_completedCount/${widget.program.exerciseCount} exercises done',
                style: AppTypography.bodySmall.copyWith(
                  color: _textSecondary.withOpacity(0.7),
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            height: 1,
            color: _cardBorder,
          ),
          const SizedBox(height: 14),
          Text(
            'You completed today\'s session with steady progress.',
            style: AppTypography.bodySmall.copyWith(
              color: _textSecondary.withOpacity(0.5),
              fontSize: 13,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  // ─── STAT ROW ───────────────────────────────────────────────────
  Widget _buildStatRow() {
    return Row(
      children: [
        _statChip(Icons.timer_outlined, 'Total Time', _duration),
        const SizedBox(width: 8),
        _statChip(Icons.check_circle_outline_rounded, 'Exercises Done',
            '$_completedCount/${widget.program.exerciseCount}'),
        const SizedBox(width: 8),
        _statChip(Icons.category_outlined, 'Session Type',
            widget.program.categoryLabel),
      ],
    );
  }

  Widget _statChip(IconData icon, String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: _cardBase,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
          border: Border.all(color: _cardBorder),
        ),
        child: Column(
          children: [
            Icon(icon,
                size: 18, color: BodyColors.accentPrimary.withOpacity(0.5)),
            const SizedBox(height: 8),
            Text(
              label,
              style: AppTypography.labelSmall.copyWith(
                color: _textSecondary.withOpacity(0.5),
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: AppTypography.titleSmall.copyWith(
                color: _textPrimary.withOpacity(0.85),
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  // ─── EXERCISE LIST ──────────────────────────────────────────────
  Widget _buildExerciseList() {
    return Container(
      padding: BodySpacing.cardPadding,
      decoration: BoxDecoration(
        color: _cardBase,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXLarge),
        border: Border.all(color: _cardBorder),
      ),
      child: Column(
        children: widget.program.exercises.asMap().entries.map((entry) {
          final exercise = entry.value;
          final isLast = entry.key == widget.program.exercises.length - 1;
          return Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
            child: Row(
              children: [
                Icon(Icons.check_rounded,
                    size: 16,
                    color: BodyColors.success.withOpacity(0.7)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    exercise.name,
                    style: AppTypography.bodyMedium.copyWith(
                      color: _textPrimary.withOpacity(0.75),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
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

  // ─── RECOMMENDATION ─────────────────────────────────────────────
  Widget _buildRecommendation() {
    return Container(
      padding: BodySpacing.cardPadding,
      decoration: BoxDecoration(
        color: BodyColors.accentPrimary.withOpacity(0.04),
        borderRadius: BorderRadius.circular(AppSpacing.radiusXLarge),
        border:
            Border.all(color: BodyColors.accentPrimary.withOpacity(0.12)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.arrow_forward_rounded,
              size: 18, color: BodyColors.accentPrimary.withOpacity(0.6)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Keep building your routine',
                  style: AppTypography.titleSmall.copyWith(
                    color: _textPrimary.withOpacity(0.85),
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Try this again tomorrow',
                  style: AppTypography.bodySmall.copyWith(
                    color: _textSecondary.withOpacity(0.55),
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
                Text(
                  'Explore another beginner-safe program',
                  style: AppTypography.bodySmall.copyWith(
                    color: _textSecondary.withOpacity(0.55),
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── ACTIONS ────────────────────────────────────────────────────
  Widget _buildActions(BuildContext context) {
    return Column(
      children: [
        // Secondary row: Repeat + Explore
        Row(
          children: [
            Expanded(
              child: _secondaryButton(
                icon: Icons.replay_rounded,
                label: 'Repeat Program',
                onTap: () => Navigator.of(context).pop(),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _secondaryButton(
                icon: Icons.explore_outlined,
                label: 'Explore Body',
                onTap: () =>
                    Navigator.of(context).popUntil((r) => r.isFirst),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Primary: Done
        SizedBox(
          width: double.infinity,
          height: 56,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: BodyGradients.primaryButton,
              borderRadius: BorderRadius.circular(AppSpacing.radiusXLarge),
              boxShadow: [
                BoxShadow(
                  color: BodyColors.accentShadow,
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius:
                    BorderRadius.circular(AppSpacing.radiusXLarge),
                onTap: () =>
                    Navigator.of(context).popUntil((r) => r.isFirst),
                child: Center(
                  child: Text(
                    'Done',
                    style: AppTypography.buttonText.copyWith(
                      color: _textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Tertiary: Try Form Check
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const FormCheckEntryScreen()),
            );
          },
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Form Check — coming soon',
                style: AppTypography.labelMedium.copyWith(
                  color: _textSecondary.withOpacity(0.45),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.chevron_right,
                  size: 16, color: _textSecondary.withOpacity(0.35)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _secondaryButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: BodyColors.surfaceHigh,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
          border: Border.all(color: BodyColors.mutedBorder),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon,
                size: 16, color: _textSecondary.withOpacity(0.6)),
            const SizedBox(width: 8),
            Text(
              label,
              style: AppTypography.labelMedium.copyWith(
                color: _textPrimary.withOpacity(0.7),
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
