import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../../constants/app_spacing.dart';
import '../../../constants/app_typography.dart';
import '../models/fitness_exercise.dart';
import '../screens/ai_program_detail_screen.dart';
import 'shared/body_card.dart';
import 'shared/body_badge.dart';

// RECOMMENDED CARD (kucuk, yatay scroll)
class RecommendedProgramCard extends StatelessWidget {
  final FitnessProgram program;
  const RecommendedProgramCard({super.key, required this.program});

  @override
  Widget build(BuildContext context) {
    final color = program.categoryColor;
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => AIProgramDetailScreen(program: program)),
      ),
      child: Container(
        width: 150,
        margin: const EdgeInsets.only(right: 12),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.4),
              blurRadius: 16,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Layer 1: Base gradient
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      const Color(0xFF1E1A17),
                      const Color(0xFF1A1714),
                    ],
                  ),
                ),
              ),
            ),
            // Layer 2: Ambient category-tinted glow
            Positioned(
              top: -20,
              right: -20,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      color.withValues(alpha: 0.12),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            // Layer 3: Soft ambient silhouette
            Positioned(
              right: -8,
              bottom: 30,
              child: Icon(
                _getIconData(program.icon),
                size: 64,
                color: color.withValues(alpha: 0.06),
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
                      Colors.white.withValues(alpha: 0.05),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            // Layer 5: Content
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: color.withValues(alpha: 0.08),
                      ),
                    ),
                    child: Icon(
                      _getIconData(program.icon),
                      color: color.withValues(alpha: 0.8),
                      size: 24,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    program.name,
                    style: AppTypography.titleSmall.copyWith(
                      color: BodyColors.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    program.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySmall.copyWith(
                      color: BodyColors.textSecondary.withValues(alpha: 0.55),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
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

