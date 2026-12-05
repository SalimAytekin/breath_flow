import 'package:flutter/material.dart';
import '../../../../constants/app_colors.dart';
import '../../../../constants/app_spacing.dart';

class BodyCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color? customColor;
  final LinearGradient? gradient;

  const BodyCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = BodySpacing.cardPadding,
    this.customColor,
    this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = customColor ?? BodyColors.surface;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: gradient == null ? bgColor : null,
          gradient: gradient,
          borderRadius: BorderRadius.circular(AppSpacing.radiusXLarge),
          border: Border.all(
            color: BodyColors.cardBorder,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: BodyColors.shadowDark,
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}
