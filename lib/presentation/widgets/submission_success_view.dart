import 'package:flutter/material.dart';
import 'package:mmf/core/theme/app_colors.dart';
import 'package:mmf/core/theme/app_spacing.dart';
import 'package:mmf/presentation/widgets/primary_button.dart';

class SubmissionSuccessView extends StatelessWidget {
  const SubmissionSuccessView({super.key, required this.refNo, required this.onNewForm});

  final String refNo;

  final VoidCallback onNewForm;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: SafeArea(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSpacing.maxLoginWidth),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                decoration: const BoxDecoration(color: AppColors.accentSoft, shape: BoxShape.circle),
                height: AppSpacing.successBadgeSize,
                width: AppSpacing.successBadgeSize,
                child: const Icon(Icons.check_rounded, color: AppColors.accent, size: AppSpacing.iconXl),
              ),
              const SizedBox(height: AppSpacing.xxl),
              Semantics(header: true, child: const Text('Form Submitted', style: TextStyle(color: AppColors.ink, fontSize: 32, fontWeight: FontWeight.w400, height: 1.15, letterSpacing: -0.6), textAlign: TextAlign.center)),
              const SizedBox(height: AppSpacing.md),
              SelectableText.rich(
                TextSpan(
                  children: [
                    const TextSpan(text: 'Thank you. Your household details have been recorded with the mahalla under reference number '),
                    TextSpan(style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w600), text: refNo),
                    const TextSpan(text: '. Please keep it for any follow-up.'),
                  ],
                ),
                style: const TextStyle(color: AppColors.muted, fontSize: 15, height: 1.4),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xxxl),
              PrimaryButton(icon: Icons.add_rounded, onPressed: onNewForm, text: 'Fill Another Form'),
            ],
          ),
        ),
      ),
    ),
  );
}
