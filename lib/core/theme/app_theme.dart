import 'package:flutter/material.dart';
import 'package:mmf/core/theme/app_colors.dart';
import 'package:mmf/core/theme/app_spacing.dart';

abstract final class AppTheme {
  static const String fontFamily = 'SFProDisplay';

  static ThemeData get light => ThemeData(
    bottomSheetTheme: const BottomSheetThemeData(backgroundColor: AppColors.surface, shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.card))), surfaceTintColor: AppColors.transparent),
    colorScheme: ColorScheme.fromSeed(error: AppColors.danger, primary: AppColors.ink, secondary: AppColors.accent, seedColor: AppColors.accent, surface: AppColors.surface),
    dividerTheme: const DividerThemeData(color: AppColors.line, space: AppSpacing.hairline, thickness: AppSpacing.hairline),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.ink,
        elevation: 0,
        foregroundColor: AppColors.onInk,
        minimumSize: const Size.fromHeight(AppSpacing.controlHeight),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
        shadowColor: AppColors.transparent,
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontFamily: fontFamily, fontSize: 16, fontWeight: FontWeight.w500),
      ),
    ),
    fontFamily: fontFamily,
    inputDecorationTheme: InputDecorationTheme(
      border: _outline(AppColors.transparent),
      contentPadding: const EdgeInsets.all(AppSpacing.lg),
      enabledBorder: _outline(AppColors.transparent),
      errorBorder: _outline(AppColors.danger),
      errorStyle: const TextStyle(color: AppColors.danger, fontFamily: fontFamily, fontSize: 13),
      fillColor: AppColors.field,
      filled: true,
      focusedBorder: _outline(AppColors.transparent),
      focusedErrorBorder: _outline(AppColors.danger),
      hintStyle: const TextStyle(color: AppColors.muted, fontFamily: fontFamily, fontSize: 15),
      hoverColor: AppColors.transparent,
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.ink,
        minimumSize: const Size.fromHeight(AppSpacing.controlHeight),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl),
        shape: const StadiumBorder(),
        side: const BorderSide(color: AppColors.ink, width: AppSpacing.borderThin),
        textStyle: const TextStyle(fontFamily: fontFamily, fontSize: 16, fontWeight: FontWeight.w500),
      ),
    ),
    scaffoldBackgroundColor: AppColors.canvas,
    snackBarTheme: SnackBarThemeData(backgroundColor: AppColors.ink, behavior: SnackBarBehavior.floating, elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg))),
    textSelectionTheme: const TextSelectionThemeData(cursorColor: AppColors.accent),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: AppColors.ink, fontSize: 16),
      bodyMedium: TextStyle(color: AppColors.ink, fontSize: 14),
      titleLarge: TextStyle(color: AppColors.ink, fontSize: 28, fontWeight: FontWeight.w500),
      titleMedium: TextStyle(color: AppColors.ink, fontSize: 18, fontWeight: FontWeight.w500),
    ),
    useMaterial3: true,
  );

  static OutlineInputBorder _outline(Color color) => OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.lg), borderSide: BorderSide(color: color, width: AppSpacing.borderThin));
}
