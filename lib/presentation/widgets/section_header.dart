import 'package:flutter/material.dart';
import 'package:mmf/core/theme/app_colors.dart';
import 'package:mmf/core/theme/app_spacing.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.number, required this.title});

  final String number;
  final String title;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Row(
      children: [
        Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(AppRadius.pill), color: AppColors.accent),
          height: AppSpacing.numberChipHeight,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: ExcludeSemantics(child: Text(number, style: const TextStyle(color: AppColors.onInk, fontSize: 13, fontWeight: FontWeight.w500))),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(child: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.ink, fontSize: 20, fontWeight: FontWeight.w500, letterSpacing: -0.3))),
      ],
    ),
  );
}
