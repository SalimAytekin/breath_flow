import 'package:flutter/material.dart';
import '../../../../constants/app_colors.dart';
import '../../../../constants/app_spacing.dart';
import '../../../../constants/app_typography.dart';

class BodyStickyBottomAction extends StatelessWidget {
  final Widget child;

  const BodyStickyBottomAction({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: AppSpacing.pageHorizontal,
        right: AppSpacing.pageHorizontal,
        top: BodySpacing.sectionGap,
        bottom: AppSpacing.bottomSafe(context),
      ),
      decoration: BoxDecoration(
        color: BodyColors.background.withValues(alpha: 0.95),
        boxShadow: [
          BoxShadow(
            color: BodyColors.background,
            blurRadius: 20,
            offset: const Offset(0, -10),
            spreadRadius: 5,
          ),
        ],
      ),
      child: child,
    );
  }
}
