import 'package:flutter/material.dart';
import 'package:mmf/core/theme/app_colors.dart';
import 'package:mmf/core/theme/app_spacing.dart';

class EyebrowLabel extends StatelessWidget {
  const EyebrowLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Flexible(child: Text(text.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.muted, fontSize: 12, fontWeight: FontWeight.w500, letterSpacing: 1.2))),
      const SizedBox(width: AppSpacing.sm),
      Container(decoration: const BoxDecoration(color: AppColors.accent, shape: BoxShape.circle), height: AppSpacing.statusDotSize, width: AppSpacing.statusDotSize),
    ],
  );
}
