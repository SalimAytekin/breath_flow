import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../../constants/app_spacing.dart';
import '../../../constants/app_typography.dart';
import '../models/fitness_exercise.dart';
import '../screens/ai_program_detail_screen.dart';
import 'shared/body_card.dart';

// TODAY'S WORKOUT KARTI (HERO CARD)
class TodaysWorkoutCard extends StatelessWidget {
  final FitnessProgram program;
  const TodaysWorkoutCard({super.key, required this.program});

  @override
  Widget build(BuildContext context) {
    final color = program.categoryColor;

    return GestureDetector(
      onTap: () => _goToDetail(context),
      child: Container(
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
            // Layer 1: Base warm gradient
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
            // Layer 2: Ambient warm glow right side (art area)
            Positioned(
              right: -20,
              top: -30,
              bottom: -30,
              width: 220,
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
            // Layer 3: Ambient posture silhouette (placeholder art)
            Positioned(
              right: 20,
              bottom: 10,
              child: Icon(
                Icons.self_improvement,
                size: 120,
                color: const Color(0xFFC4956A).withValues(alpha: 0.08),
              ),
            ),
            Positioned(
              right: 50,
              top: 20,
              child: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFFC4956A).withValues(alpha: 0.1),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            // Layer 4: Top edge highlight
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 1,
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
            // Layer 5: Content
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        'TODAY\'S RECOMMENDATION',
                        style: AppTypography.labelSmall.copyWith(
                          color: const Color(0xFFC4956A).withValues(alpha: 0.7),
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.2,
                          fontSize: 10,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.08),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.06),
                          ),
                        ),
                        child: Icon(
                          Icons.info_outline,
                          color: Colors.white.withValues(alpha: 0.5),
                          size: 14,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    program.name,
                    style: AppTypography.titleLarge.copyWith(
                      color: BodyColors.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 24,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Improve your alignment',
                    style: AppTypography.bodySmall.copyWith(
                      color: BodyColors.textSecondary.withValues(alpha: 0.65),
                      fontSize: 14,
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              const Color(0xFF3A3028),
                              const Color(0xFF2E2620),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: const Color(0xFF5A4D42).withValues(alpha: 0.5),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.25),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Start Session',
                              style: AppTypography.labelMedium.copyWith(
                                color: const Color(0xFFF2EDE8),
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Icon(Icons.chevron_right, color: const Color(0xFFC4956A).withValues(alpha: 0.8), size: 16),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [
                              const Color(0xFF3A3028),
                              const Color(0xFF2E2620),
                            ],
                          ),
                          border: Border.all(
                            color: const Color(0xFF5A4D42).withValues(alpha: 0.5),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.2),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.play_arrow_rounded,
                          color: const Color(0xFFF2EDE8),
                          size: 18,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _goToDetail(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AIProgramDetailScreen(program: program)),
    );
  }

  IconData _getIconData(String emoji) {
    switch (emoji) {
      case '🧘': return Icons.self_improvement;
      case '💪': return Icons.fitness_center;
      case '🌊': return Icons.water;
      default: return Icons.fitness_center;
    }
  }
}

