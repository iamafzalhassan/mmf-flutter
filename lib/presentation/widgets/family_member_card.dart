import 'package:flutter/material.dart';
import 'package:mmf/core/theme/app_colors.dart';
import 'package:mmf/core/theme/app_spacing.dart';
import 'package:mmf/domain/entities/family_member.dart';
import 'package:mmf/presentation/cubits/main_form_cubit.dart';

class FamilyMemberCard extends StatelessWidget {
  const FamilyMemberCard({super.key, required this.member, required this.onRemove, required this.onTap});

  final FamilyMember member;

  final VoidCallback onRemove;
  final VoidCallback onTap;

  Widget _buildHeadTag() => Container(
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(AppRadius.pill), color: AppColors.accentSoft),
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xxs),
    child: const Text('Head', style: TextStyle(color: AppColors.accent, fontSize: 12, fontWeight: FontWeight.w500)),
  );

  Widget _buildActionButton({required Color color, required IconData icon, required VoidCallback onPressed, required String tooltip}) => IconButton(
    icon: Icon(icon, size: AppSpacing.iconMd),
    onPressed: onPressed,
    style: IconButton.styleFrom(backgroundColor: AppColors.surface, fixedSize: const Size.square(AppSpacing.iconButtonSize), foregroundColor: color),
    tooltip: tooltip,
  );

  @override
  Widget build(BuildContext context) {
    final isHead = member.relationship == MainFormCubit.headOfFamily;

    return Material(
      color: AppColors.surfaceMuted,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg), side: BorderSide(color: isHead ? AppColors.accent : AppColors.line, width: AppSpacing.borderThin)),
      child: InkWell(
        customBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              Container(
                decoration: BoxDecoration(color: isHead ? AppColors.accent : AppColors.surface, shape: BoxShape.circle),
                height: AppSpacing.avatarSize,
                width: AppSpacing.avatarSize,
                child: Icon(isHead ? Icons.star_rounded : Icons.person_rounded, color: isHead ? AppColors.onInk : AppColors.muted, size: AppSpacing.iconLg),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(member.fullName.isNotEmpty ? member.fullName : 'Unnamed Member', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.ink, fontSize: 16, fontWeight: FontWeight.w500)),
                        ),
                        if (isHead) ...[const SizedBox(width: AppSpacing.sm), _buildHeadTag()],
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(member.relationship.isNotEmpty ? member.relationship : 'No relationship set', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.muted, fontSize: 14)),
                    if (member.mobile.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        children: [
                          const Icon(Icons.phone_rounded, color: AppColors.muted, size: AppSpacing.iconXs),
                          const SizedBox(width: AppSpacing.xs),
                          Flexible(child: Text(member.mobile, maxLines: 1, style: const TextStyle(color: AppColors.muted, fontSize: 13))),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              _buildActionButton(color: AppColors.ink, icon: Icons.edit_outlined, onPressed: onTap, tooltip: 'Edit member'),
              const SizedBox(width: AppSpacing.xs),
              _buildActionButton(color: AppColors.danger, icon: Icons.delete_outline_rounded, onPressed: onRemove, tooltip: 'Remove member'),
            ],
          ),
        ),
      ),
    );
  }
}
