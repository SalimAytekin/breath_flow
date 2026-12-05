import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../../constants/app_typography.dart';
import '../screens/form_check_entry_screen.dart';

// AI POSTURE SCAN BANNER
class PostureScanBanner extends StatelessWidget {
  const PostureScanBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const FormCheckEntryScreen()),
      ),
      child: Container(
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
            // Base
            Positioned.fill(
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF1A1917),
                      Color(0xFF171614),
                    ],
                  ),
                ),
              ),
            ),
            // Subtle body silhouette hint (right side)
            Positioned(
              right: 10,
              top: 8,
              bottom: 8,
              child: Icon(
                Icons.accessibility_new_rounded,
                size: 72,
                color: BodyColors.accentPrimary.withValues(alpha: 0.04),
              ),
            ),
            // Top edge
            Positioned(
              top: 0, left: 0, right: 0, height: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.transparent,
                      Colors.white.withValues(alpha: 0.04),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          const Color(0xFF2A2420),
                          const Color(0xFF221E1A),
                        ],
                      ),
                      border: Border.all(
                        color: const Color(0xFF3A3028).withValues(alpha: 0.6),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        'AI',
                        style: AppTypography.labelSmall.copyWith(
                          color: const Color(0xFFC4956A).withValues(alpha: 0.85),
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'AI Form Check',
                              style: AppTypography.titleSmall.copyWith(
                                color: BodyColors.textPrimary,
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFFC4956A).withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                'BETA',
                                style: AppTypography.labelSmall.copyWith(
                                  color: const Color(0xFFC4956A).withValues(alpha: 0.8),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 9,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Get personalized feedback to move safely and see real progress.',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.bodySmall.copyWith(
                            color: BodyColors.textSecondary.withValues(alpha: 0.55),
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                const Color(0xFF2E2820),
                                const Color(0xFF28221C),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFF4A3D33).withValues(alpha: 0.5),
                            ),
                          ),
                          child: Text(
                            'Learn More >',
                            style: AppTypography.labelSmall.copyWith(
                              color: const Color(0xFFF2EDE8),
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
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
}
