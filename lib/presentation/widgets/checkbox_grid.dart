import 'package:flutter/material.dart';
import 'package:mmf/core/theme/app_colors.dart';
import 'package:mmf/core/theme/app_spacing.dart';
import 'package:mmf/core/theme/app_theme.dart';

class CheckboxGrid extends StatelessWidget {
  const CheckboxGrid({super.key, required this.items, required this.selectedItems, required this.onChanged});

  final List<String> items;
  final List<String> selectedItems;

  final ValueChanged<String> onChanged;

  Widget _buildOption(String item) {
    final isSelected = selectedItems.contains(item);
    return Semantics(
      checked: isSelected,
      child: Material(
        color: AppColors.transparent,
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: () => onChanged(item),
          child: AnimatedContainer(
            constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(AppRadius.pill), color: isSelected ? AppColors.ink : AppColors.field),
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.md),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isSelected) ...[const Icon(Icons.check_rounded, color: AppColors.accent, size: AppSpacing.iconSm), const SizedBox(width: AppSpacing.sm)],
                Flexible(child: Text(item, style: TextStyle(color: isSelected ? AppColors.onInk : AppColors.ink, fontFamily: AppTheme.fontFamily, fontSize: 15, fontWeight: isSelected ? FontWeight.w500 : FontWeight.w400))),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Wrap(runSpacing: AppSpacing.sm, spacing: AppSpacing.sm, children: [for (final item in items) _buildOption(item)]);
}
