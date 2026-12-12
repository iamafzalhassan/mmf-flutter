import 'package:flutter/material.dart';
import 'package:mmf/core/theme/app_colors.dart';
import 'package:mmf/core/theme/app_spacing.dart';

class DetailRow extends StatelessWidget {
  const DetailRow({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 2, child: Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 14))),
        const SizedBox(width: AppSpacing.lg),
        Expanded(flex: 3, child: SelectableText(value, style: const TextStyle(color: AppColors.ink, fontSize: 14, fontWeight: FontWeight.w500))),
      ],
    ),
  );
}
