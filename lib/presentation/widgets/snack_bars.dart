import 'package:flutter/material.dart';
import 'package:mmf/core/theme/app_colors.dart';
import 'package:mmf/core/theme/app_spacing.dart';

extension SnackBars on BuildContext {
  void showErrorSnackBar(String message) => _showSnackBar(icon: Icons.error_rounded, iconColor: AppColors.danger, message: message);

  void showSuccessSnackBar(String message) => _showSnackBar(icon: Icons.check_circle_rounded, iconColor: AppColors.accent, message: message);

  void _showSnackBar({required IconData icon, required Color iconColor, required String message}) =>
      ScaffoldMessenger.of(this)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Row(children: [Icon(icon, color: iconColor, size: AppSpacing.iconLg), const SizedBox(width: AppSpacing.md), Expanded(child: Text(message, style: const TextStyle(color: AppColors.onInk, fontSize: 15)))]),
            margin: EdgeInsets.only(bottom: MediaQuery.sizeOf(this).height - AppSpacing.snackBarTopOffset, left: AppSpacing.xl, right: AppSpacing.xl),
          ),
        );
}
