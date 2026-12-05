import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_mode_provider.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_typography.dart';
import '../../constants/app_spacing.dart';

class ModeSectionLabel extends StatelessWidget {
  final String text;
  final bool useAccentColor;
  final bool useDisplayFont;

  const ModeSectionLabel({
    super.key,
    required this.text,
    this.useAccentColor = false,
    this.useDisplayFont = false,
  });

  @override
  Widget build(BuildContext context) {
    final isBody = Provider.of<AppModeProvider>(context).isBodyMode;

    if (isBody) {
      // Body Modu: Structural, ALL CAPS, daha belirgin letter spacing.
      return Text(
        text.toUpperCase(),
        style: AppTypography.labelLarge.copyWith(
          color: useAccentColor ? BodyColors.accentPrimary : BodyColors.textSecondary,
          fontWeight: FontWeight.w800,
          letterSpacing: BodySpacing.labelLetterSpacing,
          fontSize: 12,
        ),
      );
    } else {
      // Mind Modu: Daha duygu odaklı, normal casing, Nunito (veya premium için Cinzel)
      if (useDisplayFont) {
        return Text(
          text,
          style: AppTypography.brandDisplayS.copyWith(
            color: useAccentColor ? AppColors.primaryAccent : AppColors.textSecondary,
          ),
        );
      }
      return Text(
        text,
        style: AppTypography.titleSmall.copyWith(
          color: useAccentColor ? AppColors.primaryAccent : AppColors.textSecondary,
          fontWeight: FontWeight.w600,
        ),
      );
    }
  }
}
