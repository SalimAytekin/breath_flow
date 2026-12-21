import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_mode_provider.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_typography.dart';
import 'package:breathe_flow/utils/locale_case.dart';

class ModeBadge extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color? customColor;
  final bool isSolid;

  const ModeBadge({
    super.key,
    required this.label,
    this.icon,
    this.customColor,
    this.isSolid = false,
  });

  @override
  Widget build(BuildContext context) {
    final isBody = Provider.of<AppModeProvider>(context).isBodyMode;
    
    // Default accent colors based on mode. Override with customColor if provided (e.g. category colors).
    final baseColor = customColor ?? 
        (isBody ? BodyColors.accentPrimary : AppColors.primaryAccent);
        
    final bgColor = isSolid 
        ? baseColor 
        : baseColor.withValues(alpha: 0.12);
        
    final textColor = isSolid 
        ? (isBody ? BodyColors.background : AppColors.primaryBackground) 
        : baseColor;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
        border: isSolid ? null : Border.all(
          color: baseColor.withValues(alpha: 0.25),
          width: 0.5,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 10, color: textColor),
            const SizedBox(width: 4),
          ],
          Text(
            label.upperIn(context),
            style: AppTypography.labelSmall.copyWith(
              color: textColor,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
