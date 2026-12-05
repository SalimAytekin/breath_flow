import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../../constants/app_spacing.dart';
import '../../../constants/app_typography.dart';
import '../data/fitness_content.dart';
import '../models/fitness_exercise.dart';
import '../widgets/shared/body_scaffold.dart';
import '../widgets/shared/body_badge.dart';

/// Form Check Entry Screen — Limited beta feature entry point.
/// Shows supported exercises (Sit-to-Stand, Wall Push-Up), how it works,
/// phone setup tips, and a primary CTA to start form check.
class FormCheckEntryScreen extends StatefulWidget {
  const FormCheckEntryScreen({super.key});

  @override
  State<FormCheckEntryScreen> createState() => _FormCheckEntryScreenState();
}

class _FormCheckEntryScreenState extends State<FormCheckEntryScreen> {
  FitnessExercise? _selectedExercise;

  // ─── COLORS ────────────────────────────────────────────────────
  static const _textPrimary = Color(0xFFF2EDE8);
  static const _textSecondary = Color(0xFF9999AA);
  static const _warmAccent = Color(0xFFC4956A);
  static const _cardBase = Color(0xFF1C1A1F);
  static const _cardBorder = Color(0xFF2E2A35);

  // Supported exercises only
  static final List<FitnessExercise> _mockExercises = [
    FitnessContent.squat,
    FitnessContent.inclinePushUp,
    FitnessContent.wallAngel,
  ];

  @override
  Widget build(BuildContext context) {
    return BodyScaffold(
      child: Stack(
        children: [
          CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // ─── HEADER ──────────────────────────────────────
              SliverToBoxAdapter(child: _buildHeader(context)),

              // ─── INTRO CARD ──────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.pageHorizontal),
                  child: _buildIntroCard(),
                ),
              ),

              const SliverToBoxAdapter(
                  child: SizedBox(height: BodySpacing.sectionGap)),

              // ─── SUPPORTED EXERCISES ─────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.pageHorizontal),
                  child: Text(
                    'SUPPORTED EXERCISES',
                    style: AppTypography.labelSmall.copyWith(
                      color: _warmAccent.withOpacity(0.5),
                      fontWeight: FontWeight.w700,
                      letterSpacing: BodySpacing.labelLetterSpacing,
                      fontSize: 10,
                    ),
                  ),
                ),
              ),
              const SliverToBoxAdapter(
                  child: SizedBox(height: BodySpacing.sectionLabelGap)),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.pageHorizontal),
                  child: Row(
                    children: _mockExercises.map((exercise) {
                      final isSelected = _selectedExercise?.id == exercise.id;
                      final e = exercise;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: exercise == _mockExercises.first
                                ? 6
                                : 0,
                            left: exercise == _mockExercises.last
                                ? 6
                                : 0,
                          ),
                          child: _ExerciseCard(
                            exercise: e,
                            isSelected: isSelected,
                            onTap: () => setState(
                                () => _selectedExercise = exercise),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),

              const SliverToBoxAdapter(
                  child: SizedBox(height: BodySpacing.sectionGap)),

              // ─── HOW IT WORKS ────────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.pageHorizontal),
                  child: Text(
                    'HOW IT WORKS',
                    style: AppTypography.labelSmall.copyWith(
                      color: _warmAccent.withOpacity(0.5),
                      fontWeight: FontWeight.w700,
                      letterSpacing: BodySpacing.labelLetterSpacing,
                      fontSize: 10,
                    ),
                  ),
                ),
              ),
              const SliverToBoxAdapter(
                  child: SizedBox(height: BodySpacing.sectionLabelGap)),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.pageHorizontal),
                  child: _buildHowItWorks(),
                ),
              ),

              const SliverToBoxAdapter(
                  child: SizedBox(height: BodySpacing.sectionGap)),

              // ─── PHONE SETUP TIPS ────────────────────────────
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.pageHorizontal),
                  child: Text(
                    'PHONE SETUP TIPS',
                    style: AppTypography.labelSmall.copyWith(
                      color: _warmAccent.withOpacity(0.5),
                      fontWeight: FontWeight.w700,
                      letterSpacing: BodySpacing.labelLetterSpacing,
                      fontSize: 10,
                    ),
                  ),
                ),
              ),
              const SliverToBoxAdapter(
                  child: SizedBox(height: BodySpacing.sectionLabelGap)),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.pageHorizontal),
                  child: _buildPhoneSetupCard(),
                ),
              ),

              // Bottom padding for sticky button
              SliverToBoxAdapter(
                child: SizedBox(
                    height: 100 + MediaQuery.of(context).padding.bottom),
              ),
            ],
          ),

          // ─── STICKY START BUTTON ──────────────────────────────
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
  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          AppSpacing.pageHorizontal,
          MediaQuery.of(context).padding.top + 16,
          AppSpacing.pageHorizontal,
          BodySpacing.sectionGap),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row: Back + Title + Info
          Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: BodyColors.surfaceHigh,
                    borderRadius:
                        BorderRadius.circular(AppSpacing.radiusMedium),
                    border: Border.all(color: BodyColors.mutedBorder),
                  ),
                  child: const Icon(Icons.arrow_back_ios_new_rounded,
                      color: _textPrimary, size: 17),
                ),
              ),
              const SizedBox(width: 14),
              Text(
                'Form Check',
                style: AppTypography.headlineLarge.copyWith(
                  color: _textPrimary,
                  fontWeight: FontWeight.w800,
                  fontSize: 20,
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () {
                  // Show info dialog about Form Check beta
                },
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: BodyColors.surfaceHigh,
                    shape: BoxShape.circle,
                    border: Border.all(color: BodyColors.mutedBorder),
                  ),
                  child: Icon(Icons.info_outline_rounded,
                      size: 16, color: _textSecondary.withOpacity(0.5)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─── INTRO CARD ─────────────────────────────────────────────────
  Widget _buildIntroCard() {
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Move with guided\nform feedback',
            style: AppTypography.headlineLarge.copyWith(
              color: _textPrimary,
              fontWeight: FontWeight.w800,
              fontSize: 22,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Coming soon. Camera guidance opens one exercise at a time, once it passes our accuracy tests.',
            style: AppTypography.bodyMedium.copyWith(
              color: _textSecondary.withOpacity(0.6),
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _featureChip(Icons.videocam_outlined, 'Coming soon'),
              const SizedBox(width: 8),
              _featureChip(Icons.lock_outline_rounded, 'Privacy-first'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _featureChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: BodyColors.surfaceOverlay.withOpacity(0.5),
        borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
        border: Border.all(color: BodyColors.mutedBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: _textSecondary.withOpacity(0.5)),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppTypography.labelSmall.copyWith(
              color: _textPrimary.withOpacity(0.6),
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ─── HOW IT WORKS ───────────────────────────────────────────────
  Widget _buildHowItWorks() {
    final steps = [
      _StepData('1', Icons.list_alt_rounded,
          'Choose a supported exercise'),
      _StepData('2', Icons.phone_android_rounded,
          'Set up your phone'),
      _StepData('3', Icons.play_circle_outline_rounded,
          'Start camera guidance'),
    ];

    return Container(
      padding: BodySpacing.cardPadding,
      decoration: BoxDecoration(
        color: _cardBase,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXLarge),
        border: Border.all(color: _cardBorder),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: steps.map((step) {
          return Expanded(
            child: Column(
              children: [
                // Step number + icon
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: BodyColors.surfaceOverlay.withOpacity(0.6),
                        shape: BoxShape.circle,
                        border: Border.all(color: BodyColors.mutedBorder),
                      ),
                      child: Icon(step.icon,
                          size: 20,
                          color: BodyColors.accentPrimary.withOpacity(0.6)),
                    ),
                    Positioned(
                      top: 0,
                      left: 0,
                      child: Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          color: BodyColors.accentPrimary.withOpacity(0.15),
                          shape: BoxShape.circle,
                          border: Border.all(
                              color:
                                  BodyColors.accentPrimary.withOpacity(0.3)),
                        ),
                        child: Center(
                          child: Text(
                            step.number,
                            style: AppTypography.labelSmall.copyWith(
                              color: BodyColors.accentPrimary,
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  step.label,
                  style: AppTypography.labelSmall.copyWith(
                    color: _textSecondary.withOpacity(0.6),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    height: 1.3,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  // ─── PHONE SETUP CARD ──────────────────────────────────────────
  Widget _buildPhoneSetupCard() {
    final tips = [
      'Make sure your full body or upper body is visible',
      'Use a stable phone position',
      'Good lighting helps detection',
    ];

    return Container(
      padding: BodySpacing.cardPadding,
      decoration: BoxDecoration(
        color: _cardBase,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXLarge),
        border: Border.all(color: _cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: tips
            .map((tip) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.check_circle_outline_rounded,
                          size: 16,
                          color: BodyColors.accentPrimary.withOpacity(0.6)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          tip,
                          style: AppTypography.bodyMedium.copyWith(
                            color: _textPrimary.withOpacity(0.7),
                            fontSize: 13,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ))
            .toList(),
      ),
    );
  }

  // ─── START BUTTON ───────────────────────────────────────────────
  Widget _buildStartButton(BuildContext context) {
    // Buton yalnızca doğruluk eşiğini geçmiş (isAiEnabled) bir egzersizde açılır.
    // Şu an hiçbiri geçmedi; kamera akışı da henüz bağlı değil (onTap: null).
    final isEnabled = _selectedExercise?.isAiEnabled ?? false;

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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: 56,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: isEnabled ? BodyGradients.primaryButton : null,
                color: isEnabled ? null : BodyColors.surfaceHigh,
                borderRadius:
                    BorderRadius.circular(AppSpacing.radiusXLarge),
                boxShadow: isEnabled
                    ? [
                        BoxShadow(
                          color: BodyColors.accentShadow,
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : null,
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius:
                      BorderRadius.circular(AppSpacing.radiusXLarge),
                  // Kamera akışı bağlanınca: PositioningGuideScreen'e git.
                  onTap: null,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Coming soon',
                        style: AppTypography.buttonText.copyWith(
                          color: isEnabled
                              ? _textPrimary
                              : _textSecondary.withOpacity(0.4),
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 20,
                        color: isEnabled
                            ? _textPrimary
                            : _textSecondary.withOpacity(0.3),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.lock_outline_rounded,
                  size: 12, color: _textSecondary.withOpacity(0.3)),
              const SizedBox(width: 5),
              Text(
                'Selected exercises only',
                style: AppTypography.labelSmall.copyWith(
                  color: _textSecondary.withOpacity(0.35),
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════
// PRIVATE WIDGETS
// ═══════════════════════════════════════════════════════════════════

class _StepData {
  final String number;
  final IconData icon;
  final String label;
  const _StepData(this.number, this.icon, this.label);
}

/// Supported exercise card with selection state
class _ExerciseCard extends StatelessWidget {
  final FitnessExercise exercise;
  final bool isSelected;
  final VoidCallback onTap;

  const _ExerciseCard({
    required this.exercise,
    required this.isSelected,
    required this.onTap,
  });

  static const _textPrimary = Color(0xFFF2EDE8);
  static const _textSecondary = Color(0xFF9999AA);
  static const _cardBase = Color(0xFF1C1A1F);
  static const _cardBorder = Color(0xFF2E2A35);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? BodyColors.accentPrimary.withOpacity(0.06)
              : _cardBase,
          borderRadius: BorderRadius.circular(AppSpacing.radiusXLarge),
          border: Border.all(
            color: isSelected
                ? BodyColors.accentPrimary.withOpacity(0.35)
                : _cardBorder,
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: BodyColors.accentPrimary.withOpacity(0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Exercise icon
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: BodyColors.surfaceOverlay.withOpacity(0.5),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: BodyColors.mutedBorder),
              ),
              child: Center(
                child: Text(exercise.icon,
                    style: const TextStyle(fontSize: 18)),
              ),
            ),
            const SizedBox(height: 12),

            // Name
            Text(
              exercise.name,
              style: AppTypography.titleSmall.copyWith(
                color: _textPrimary.withOpacity(isSelected ? 0.95 : 0.8),
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 4),

            // Description
            Text(
              exercise.category == FitnessCategory.muscle &&
                      exercise.id == 'e_squat'
                  ? 'Safe lower-body movement practice.'
                  : 'Guided upper-body form support.',
              style: AppTypography.bodySmall.copyWith(
                color: _textSecondary.withOpacity(0.5),
                fontSize: 11,
                height: 1.4,
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 8),

            // Level badge
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: (exercise.category == FitnessCategory.fatBurn
                        ? const Color(0xFF64FFDA)
                        : exercise.category == FitnessCategory.muscle
                            ? const Color(0xFFFF8A00)
                            : const Color(0xFFEA80FC))
                    .withOpacity(0.08),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                'Beginner',
                style: AppTypography.labelSmall.copyWith(
                  color: BodyColors.accentPrimary.withOpacity(0.7),
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Kamera koçluğu: henüz açık değil
            Row(
              children: [
                Icon(Icons.schedule_rounded,
                    size: 14,
                    color: BodyColors.textSecondary.withOpacity(0.6)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Soon',
                    style: AppTypography.labelSmall.copyWith(
                      color: BodyColors.textSecondary.withOpacity(0.6),
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(Icons.chevron_right_rounded,
                    size: 14,
                    color: _textSecondary.withOpacity(0.3)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
