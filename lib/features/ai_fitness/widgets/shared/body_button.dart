import 'package:flutter/material.dart';
import '../../../../constants/app_colors.dart';
import '../../../../constants/app_spacing.dart';
import '../../../../constants/app_typography.dart';

class BodyButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final bool isPrimary;
  final bool isLoading;
  final bool isDisabled;
  final IconData? icon;

  const BodyButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isPrimary = true,
    this.isLoading = false,
    this.isDisabled = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: (isDisabled || isLoading) ? null : onPressed,
      child: Container(
        height: 56,
        padding: AppSpacing.buttonPadding,
        decoration: BoxDecoration(
          gradient: isPrimary && !isDisabled ? BodyGradients.primaryButton : null,
          color: (!isPrimary || isDisabled) ? BodyColors.surfaceHigh : null,
          borderRadius: BorderRadius.circular(AppSpacing.radiusXLarge),
          boxShadow: isPrimary && !isDisabled
              ? [
                  BoxShadow(
                    color: BodyColors.accentShadow,
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Center(
          child: isLoading
              ? const SizedBox(
                  height: 24,
                  width: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    valueColor: AlwaysStoppedAnimation<Color>(BodyColors.textPrimary),
                  ),
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(
                        icon,
                        color: isDisabled ? BodyColors.textMuted : BodyColors.textPrimary,
                        size: AppSpacing.iconMedium,
                      ),
                      const SizedBox(width: AppSpacing.small),
                    ],
                    Text(
                      text,
                      style: AppTypography.buttonText.copyWith(
                        color: isDisabled ? BodyColors.textMuted : BodyColors.textPrimary,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
