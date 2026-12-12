import 'package:flutter/material.dart';
import 'package:mmf/core/theme/app_colors.dart';
import 'package:mmf/core/theme/app_spacing.dart';

class InfoChip extends StatelessWidget {
  const InfoChip(this.text, {super.key, this.isAccent = false});

  final bool isAccent;

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(AppRadius.pill), color: isAccent ? AppColors.accentSoft : AppColors.field),
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xxs),
    child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: isAccent ? AppColors.accent : AppColors.ink, fontSize: 12, fontWeight: FontWeight.w500)),
  );
}
