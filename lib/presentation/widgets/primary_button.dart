import 'package:flutter/material.dart';
import 'package:mmf/core/theme/app_colors.dart';
import 'package:mmf/core/theme/app_spacing.dart';
import 'package:mmf/core/theme/app_theme.dart';
import 'package:mmf/presentation/widgets/app_loader.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({super.key, this.isLoading = false, required this.text, this.icon, required this.onPressed});

  final bool isLoading;

  final String text;

  final IconData? icon;

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.ink,
    shape: const StadiumBorder(),
    child: InkWell(
      customBorder: const StadiumBorder(),
      onTap: isLoading ? null : onPressed,
      child: SizedBox(
        height: AppSpacing.controlHeight,
        width: double.infinity,
        child: Center(
          child:
              isLoading
                  ? const AppLoader(color: AppColors.onInk)
                  : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(text, style: const TextStyle(color: AppColors.onInk, fontFamily: AppTheme.fontFamily, fontSize: 16, fontWeight: FontWeight.w500, letterSpacing: 0.2)),
                      if (icon != null) ...[const SizedBox(width: AppSpacing.sm), Icon(icon, color: AppColors.accent, size: AppSpacing.iconMd)],
                    ],
                  ),
        ),
      ),
    ),
  );
}
