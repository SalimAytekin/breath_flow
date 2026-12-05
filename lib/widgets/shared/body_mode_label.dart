import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_mode_provider.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_typography.dart';

class BodyModeLabel extends StatelessWidget {
  const BodyModeLabel({super.key});

  @override
  Widget build(BuildContext context) {
    final modeProvider = Provider.of<AppModeProvider>(context);
    final isBody = modeProvider.isBodyMode;

    return GestureDetector(
      onTap: () => modeProvider.toggleMode(),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isBody 
              ? BodyColors.surfaceHigh.withValues(alpha: 0.8) 
              : AppColors.surfaceElevated.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isBody 
                ? BodyColors.accentWarm.withValues(alpha: 0.3) 
                : AppColors.primaryAccent.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isBody ? Icons.fitness_center : Icons.nights_stay,
              size: 14,
              color: isBody ? BodyColors.accentWarm : AppColors.primaryAccent,
            ),
            const SizedBox(width: 6),
            Text(
              isBody ? 'Beden Modu' : 'Zihin Modu',
              style: AppTypography.labelMedium.copyWith(
                color: isBody ? BodyColors.textPrimary : AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
