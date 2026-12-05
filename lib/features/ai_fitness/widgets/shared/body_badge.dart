import 'package:flutter/material.dart';
import '../../../../constants/app_colors.dart';
import '../../../../constants/app_typography.dart';

enum BodyBadgeType { ai, beta, premium, generic }

class BodyBadge extends StatelessWidget {
  final String label;
  final BodyBadgeType type;
  final Color? customColor;
  final IconData? icon;

  const BodyBadge({
    super.key,
    required this.label,
    this.type = BodyBadgeType.generic,
    this.customColor,
    this.icon,
  });

  const BodyBadge.ai({super.key})
      : label = 'AI SUPPORT',
        type = BodyBadgeType.ai,
        customColor = BodyColors.categoryFormControl,
        icon = Icons.auto_awesome;

  const BodyBadge.beta({super.key})
      : label = 'BETA',
        type = BodyBadgeType.beta,
        customColor = BodyColors.warning,
        icon = Icons.science;

  const BodyBadge.premium({super.key})
      : label = 'PRO',
        type = BodyBadgeType.premium,
        customColor = BodyColors.warning,
        icon = Icons.workspace_premium;

  @override
  Widget build(BuildContext context) {
    final color = customColor ?? BodyColors.accentPrimary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
          width: 0.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 10, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: AppTypography.labelSmall.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
              fontSize: 9,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
