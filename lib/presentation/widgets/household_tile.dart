import 'package:flutter/material.dart';
import 'package:mmf/core/theme/app_colors.dart';
import 'package:mmf/core/theme/app_spacing.dart';
import 'package:mmf/domain/entities/household.dart';
import 'package:mmf/presentation/widgets/info_chip.dart';
import 'package:mmf/presentation/widgets/surface_card.dart';

class HouseholdTile extends StatelessWidget {
  const HouseholdTile({super.key, required this.household, required this.onTap});

  final Household household;

  final VoidCallback onTap;

  Widget _buildMeta(IconData icon, String text) =>
      Row(mainAxisSize: MainAxisSize.min, children: [Icon(icon, color: AppColors.muted, size: AppSpacing.iconSm), const SizedBox(width: AppSpacing.xs), Text(text, style: const TextStyle(color: AppColors.muted, fontSize: 13))]);

  @override
  Widget build(BuildContext context) => SurfaceCard(
    onTap: onTap,
    padding: AppSpacing.lg,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(household.refNo, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.muted, fontSize: 13))),
            const SizedBox(width: AppSpacing.sm),
            Flexible(child: Align(alignment: Alignment.centerRight, child: InfoChip(household.route, isAccent: true))),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(household.head?.fullName ?? 'No Head of Family', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.ink, fontSize: 17, fontWeight: FontWeight.w500)),
        const SizedBox(height: AppSpacing.xxs),
        Text(household.address, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.muted, fontSize: 14)),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          runSpacing: AppSpacing.xs,
          spacing: AppSpacing.lg,
          children: [
            _buildMeta(Icons.people_outline_rounded, '${household.members.length} members'),
            _buildMeta(Icons.wc_rounded, '${household.maleCount} M · ${household.femaleCount} F'),
            _buildMeta(Icons.home_outlined, household.ownership),
            _buildMeta(Icons.family_restroom_rounded, '${household.familiesCount} families'),
          ],
        ),
      ],
    ),
  );
}
