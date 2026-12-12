import 'package:flutter/material.dart';
import 'package:mmf/core/theme/app_colors.dart';
import 'package:mmf/core/theme/app_spacing.dart';

class SurfaceCard extends StatelessWidget {
  const SurfaceCard({super.key, this.padding = AppSpacing.xl, this.onTap, required this.child});

  final double padding;

  final VoidCallback? onTap;

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(AppRadius.card),
      boxShadow: [BoxShadow(blurRadius: AppSpacing.shadowBlurCard, color: AppColors.ink.withValues(alpha: 0.04), offset: const Offset(AppSpacing.none, AppSpacing.shadowOffsetCard))],
    ),
    child: Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
      child: InkWell(customBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)), onTap: onTap, child: Padding(padding: EdgeInsets.all(padding), child: child)),
    ),
  );
}
