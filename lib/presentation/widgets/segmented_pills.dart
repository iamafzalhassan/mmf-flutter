import 'package:flutter/material.dart';
import 'package:mmf/core/theme/app_colors.dart';
import 'package:mmf/core/theme/app_spacing.dart';

class SegmentedPills extends StatelessWidget {
  const SegmentedPills({super.key, required this.selectedIndex, required this.labels, required this.onSelected});

  final int selectedIndex;

  final List<String> labels;

  final ValueChanged<int> onSelected;

  Widget _buildPill(int index) {
    final isSelected = index == selectedIndex;
    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: isSelected ? AppColors.ink : AppColors.transparent,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: () => onSelected(index),
          child: Container(
            alignment: Alignment.center,
            constraints: const BoxConstraints(minHeight: AppSpacing.iconButtonSize),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Text(labels[index], style: TextStyle(color: isSelected ? AppColors.onInk : AppColors.ink, fontSize: 14, fontWeight: FontWeight.w500)),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(AppRadius.pill), color: AppColors.surface),
    padding: const EdgeInsets.all(AppSpacing.xs),
    child: Row(mainAxisSize: MainAxisSize.min, children: [for (final (index, _) in labels.indexed) _buildPill(index)]),
  );
}
