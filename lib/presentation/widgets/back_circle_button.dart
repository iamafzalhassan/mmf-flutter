import 'package:flutter/material.dart';
import 'package:mmf/core/theme/app_colors.dart';
import 'package:mmf/core/theme/app_spacing.dart';

class BackCircleButton extends StatelessWidget {
  const BackCircleButton({super.key});

  @override
  Widget build(BuildContext context) => Tooltip(
    message: 'Back',
    child: Semantics(
      button: true,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          boxShadow: [BoxShadow(blurRadius: AppSpacing.shadowBlurSm, color: AppColors.ink.withValues(alpha: 0.06), offset: const Offset(AppSpacing.none, AppSpacing.shadowOffsetSm))],
          color: AppColors.surface,
        ),
        height: AppSpacing.backButtonSize,
        width: AppSpacing.backButtonSize,
        child: Material(
          color: AppColors.transparent,
          child: InkWell(borderRadius: BorderRadius.circular(AppRadius.pill), onTap: () => Navigator.pop(context), child: const Icon(Icons.arrow_back_rounded, color: AppColors.ink, size: AppSpacing.iconMd)),
        ),
      ),
    ),
  );
}
