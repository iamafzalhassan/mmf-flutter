import 'package:flutter/material.dart';
import 'package:mmf/core/theme/app_colors.dart';
import 'package:mmf/core/theme/app_spacing.dart';
import 'package:mmf/domain/entities/family_member.dart';
import 'package:mmf/domain/entities/household.dart';
import 'package:mmf/presentation/widgets/info_chip.dart';
import 'package:mmf/presentation/widgets/surface_card.dart';

class MemberTile extends StatelessWidget {
  const MemberTile({super.key, required this.member, required this.household, required this.onTap});

  final FamilyMember member;

  final Household household;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    onTap: onTap,
    padding: AppSpacing.lg,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(member.fullName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.ink, fontSize: 17, fontWeight: FontWeight.w500))),
            const SizedBox(width: AppSpacing.sm),
            Flexible(child: Align(alignment: Alignment.centerRight, child: InfoChip(household.route, isAccent: true))),
          ],
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          [member.relationship, member.gender, if (member.age.isNotEmpty) '${member.age} yrs'].where((part) => part.isNotEmpty).join(' · '),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: AppColors.muted, fontSize: 14),
        ),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          runSpacing: AppSpacing.xs,
          spacing: AppSpacing.sm,
          children: [
            InfoChip(household.refNo),
            if (member.mobile.isNotEmpty) InfoChip(member.mobile),
            if (member.status.isNotEmpty) InfoChip(member.status),
            for (final item in [...member.schoolEducation, ...member.professionalQualifications]) InfoChip(item),
          ],
        ),
      ],
    ),
  );
}
