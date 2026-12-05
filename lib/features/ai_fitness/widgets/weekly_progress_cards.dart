import 'package:flutter/material.dart';
import '../../../constants/app_colors.dart';
import '../../../constants/app_typography.dart';

/// Weekly Progress Stats - 3 cards referansa göre
class WeeklyProgressCards extends StatelessWidget {
  final int workouts;
  final int totalMinutes;
  final int streakDays;

  const WeeklyProgressCards({
    super.key,
    required this.workouts,
    required this.totalMinutes,
    required this.streakDays,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            icon: Icons.fitness_center,
            value: '$workouts',
            label: 'Workouts',
            subtitle: 'This Week',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            icon: Icons.access_time,
            value: '$totalMinutes',
            label: 'min',
            subtitle: 'Total Time',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            icon: Icons.local_fire_department,
            value: '$streakDays',
            label: 'Day',
            subtitle: 'Streak',
            showGradient: true,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final String subtitle;
  final bool showGradient;

  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.subtitle,
    this.showGradient = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Base
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: showGradient
                    ? LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          const Color(0xFF2A1E14),
                          const Color(0xFF1E1610),
                        ],
                      )
                    : const LinearGradient(
                        colors: [
                          Color(0xFF1E1A17),
                          Color(0xFF1A1714),
                        ],
                      ),
              ),
            ),
          ),
          // Gradient glow for streak card
          if (showGradient)
            Positioned(
              top: -10,
              right: -10,
              child: Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFFFF8A00).withValues(alpha: 0.15),
                      Colors.transparent,
                    ],
                  ),
                ),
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
                    Colors.white.withValues(alpha: showGradient ? 0.06 : 0.04),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          // Content
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  icon,
                  color: showGradient
                      ? const Color(0xFFFF8A00).withValues(alpha: 0.8)
                      : BodyColors.textSecondary.withValues(alpha: 0.45),
                  size: 18,
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      value,
                      style: AppTypography.displaySmall.copyWith(
                        color: showGradient
                            ? const Color(0xFFF2EDE8)
                            : BodyColors.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 26,
                        height: 1,
                      ),
                    ),
                    const SizedBox(width: 3),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Text(
                        label,
                        style: AppTypography.bodySmall.copyWith(
                          color: BodyColors.textSecondary.withValues(alpha: 0.55),
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: AppTypography.labelSmall.copyWith(
                    color: BodyColors.textSecondary.withValues(alpha: 0.4),
                    fontSize: 10,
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
