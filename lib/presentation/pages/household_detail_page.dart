import 'package:flutter/material.dart';
import 'package:mmf/core/theme/app_colors.dart';
import 'package:mmf/core/theme/app_spacing.dart';
import 'package:mmf/core/utils/date_formatter.dart';
import 'package:mmf/domain/entities/family_member.dart';
import 'package:mmf/domain/entities/form_options.dart';
import 'package:mmf/domain/entities/household.dart';
import 'package:mmf/presentation/widgets/back_circle_button.dart';
import 'package:mmf/presentation/widgets/detail_row.dart';
import 'package:mmf/presentation/widgets/eyebrow_label.dart';
import 'package:mmf/presentation/widgets/info_chip.dart';
import 'package:mmf/presentation/widgets/page_title.dart';
import 'package:mmf/presentation/widgets/section_card.dart';
import 'package:mmf/presentation/widgets/two_pane.dart';

class HouseholdDetailPage extends StatelessWidget {
  const HouseholdDetailPage({super.key, required this.household});

  final Household household;

  Widget _buildMember(int index, FamilyMember member) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (index > 0) const Padding(padding: EdgeInsets.symmetric(vertical: AppSpacing.lg), child: Divider()),
      Row(
        children: [
          Flexible(child: Text('${index + 1}. ${member.fullName}', style: const TextStyle(color: AppColors.ink, fontSize: 17, fontWeight: FontWeight.w500))),
          if (member.relationship.toUpperCase() == FormOptions.headOfFamily.toUpperCase()) ...[const SizedBox(width: AppSpacing.sm), const InfoChip('Head', isAccent: true)],
        ],
      ),
      const SizedBox(height: AppSpacing.xs),
      ..._buildRows({
        'Relationship': member.relationship,
        'Gender': member.gender,
        'Age': member.age,
        'Mobile': member.mobile,
        'WhatsApp': member.whatsappNo,
        'NIC': member.nationalIdNo,
        'Civil Status': member.civilStatus,
        'Status': member.status,
        'Occupation': member.occupation,
        'Special Needs': member.specialNeeds.join(', '),
        'School Education': member.schoolEducation.join(', '),
        'A/L Year': member.alYear,
        'Professional Qualifications': member.professionalQualifications.join(', '),
        'Qualification Details': member.professionalQualificationsDetails,
        'Vocational Course': member.vocationalCourseDetails,
        'Madarasa Education': member.madarasa.join(', '),
        'Ulama Qualifications': member.ulama.join(', '),
        'Zakath': member.zakath,
      }),
    ],
  );

  List<Widget> _buildRows(Map<String, String> rows) => [
    for (final entry in rows.entries)
      if (entry.value.trim().isNotEmpty) DetailRow(label: entry.key, value: entry.value),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: AppSpacing.lg),
            const Align(alignment: Alignment.centerLeft, child: BackCircleButton()),
            const SizedBox(height: AppSpacing.xxl),
            EyebrowLabel(household.route),
            const SizedBox(height: AppSpacing.md),
            PageTitle(household.head?.fullName ?? household.refNo),
            const SizedBox(height: AppSpacing.xxl),
            TwoPane(
              leading: [
                SectionCard(
                  number: '01',
                  title: 'Household',
                  children: _buildRows({
                    'Reference No': household.refNo,
                    'Admission No': household.admissionNo,
                    'Address': household.address,
                    'Route': household.route,
                    'House Ownership': household.ownership,
                    'Families in Home': '${household.familiesCount}',
                    'Members': '${household.members.length} (${household.maleCount} male, ${household.femaleCount} female)',
                    'Submitted': DateFormatter.dateTime(household.createdAt),
                  }),
                ),
              ],
              trailing: [
                SectionCard(number: '02', title: 'Family Members', children: [for (final (index, member) in household.members.indexed) _buildMember(index, member)]),
              ],
            ),
            const SizedBox(height: AppSpacing.xxl),
          ],
        ),
      ),
    ),
  );
}
