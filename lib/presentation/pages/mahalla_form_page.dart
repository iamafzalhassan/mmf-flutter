import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mmf/core/theme/app_colors.dart';
import 'package:mmf/core/theme/app_spacing.dart';
import 'package:mmf/domain/entities/family_member.dart';
import 'package:mmf/domain/entities/form_options.dart';
import 'package:mmf/presentation/cubits/main_form_cubit.dart';
import 'package:mmf/presentation/cubits/main_form_state.dart';
import 'package:mmf/presentation/pages/family_form_page.dart';
import 'package:mmf/presentation/widgets/app_dropdown.dart';
import 'package:mmf/presentation/widgets/app_text_field.dart';
import 'package:mmf/presentation/widgets/eyebrow_label.dart';
import 'package:mmf/presentation/widgets/family_member_card.dart';
import 'package:mmf/presentation/widgets/field_grid.dart';
import 'package:mmf/presentation/widgets/page_title.dart';
import 'package:mmf/presentation/widgets/primary_button.dart';
import 'package:mmf/presentation/widgets/section_card.dart';
import 'package:mmf/presentation/widgets/snack_bars.dart';
import 'package:mmf/presentation/widgets/two_pane.dart';

class MahallaFormPage extends StatefulWidget {
  const MahallaFormPage({super.key});

  @override
  State<MahallaFormPage> createState() => _MahallaFormPageState();
}

class _MahallaFormPageState extends State<MahallaFormPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  Widget _buildHouseholdSection(MainFormState state, MainFormCubit cubit) => SectionCard(
    key: ValueKey(state.refNo),
    number: '01',
    title: 'Household Information',
    children: [
      FieldGrid(
        children: [
          AppTextField(initialValue: state.refNo, label: 'Reference No', readOnly: true, suffixIcon: const Icon(Icons.lock_outline_rounded, size: AppSpacing.iconMd)),
          AppTextField(hintText: 'Enter admission number', initialValue: state.admissionNo, label: 'Admission (Sandapaname) No', onChanged: cubit.updateAdmissionNo),
          AppTextField(hintText: 'Enter full address', initialValue: state.address, isRequired: true, label: 'Address', onChanged: cubit.updateAddress),
          AppDropdown(isRequired: true, items: FormOptions.routes, label: 'Route', onChanged: cubit.updateRoute, value: state.route),
          AppDropdown(isRequired: true, items: FormOptions.ownerships, label: 'House Ownership', onChanged: cubit.updateOwnership, value: state.ownership),
          AppTextField(
            hintText: 'Enter number of families',
            initialValue: state.familiesCount,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(2)],
            isRequired: true,
            keyboardType: TextInputType.number,
            label: 'Families in Home',
            onChanged: cubit.updateFamiliesCount,
            validator: (value) {
              if (value?.isEmpty ?? true) return 'This field is required';
              final count = int.tryParse(value!);
              return count == null || count < 1 ? 'Please enter a valid number (min 1)' : null;
            },
          ),
        ],
      ),
    ],
  );

  Widget _buildFamilyMembersSection(BuildContext context, MainFormState state, MainFormCubit cubit) => SectionCard(
    number: '02',
    title: 'Family Members',
    children: [
      if (state.familyMembers.isEmpty)
        const Padding(
          padding: EdgeInsets.only(bottom: AppSpacing.xl),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline_rounded, color: AppColors.accent, size: AppSpacing.iconMd),
              SizedBox(width: AppSpacing.sm),
              Expanded(child: Text('Required to add at least one member as Head of Family.', style: TextStyle(color: AppColors.muted, fontSize: 15, height: 1.3))),
            ],
          ),
        ),
      for (final (index, member) in state.familyMembers.indexed)
        Padding(padding: const EdgeInsets.only(bottom: AppSpacing.md), child: FamilyMemberCard(member: member, onRemove: () => cubit.removeFamilyMember(index), onTap: () => _openMemberForm(context, cubit, index))),
      if (state.familyMembers.isNotEmpty) const SizedBox(height: AppSpacing.sm),
      OutlinedButton.icon(icon: const Icon(Icons.add_rounded, size: AppSpacing.iconMd), label: const Text('Add Family Member'), onPressed: () => _openMemberForm(context, cubit)),
    ],
  );

  Future<void> _openMemberForm(BuildContext context, MainFormCubit cubit, [int? index]) async {
    final member = await Navigator.push<FamilyMember>(context, MaterialPageRoute(builder: (_) => FamilyFormPage(existingMember: index == null ? null : cubit.state.familyMembers[index])));
    if (member == null) return;
    final accepted = index == null ? cubit.addFamilyMember(member) : cubit.updateFamilyMember(index, member);
    if (accepted || !context.mounted) return;
    context.showErrorSnackBar(index == null ? 'A Head of Family already exists. Only one Head of Family is allowed.' : "A Head of Family already exists. Please change the existing Head's relationship first.");
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: BlocConsumer<MainFormCubit, MainFormState>(
      builder: (context, state) {
        final cubit = context.read<MainFormCubit>();
        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: SafeArea(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(bottom: AppSpacing.xxl, top: AppSpacing.xl),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [EyebrowLabel('Kohilawatta JM & Burial Ground'), SizedBox(height: AppSpacing.md), PageTitle('Mahalla Members Details Collection Form 2025')]),
                  ),
                  TwoPane(leading: [_buildHouseholdSection(state, cubit)], trailing: [_buildFamilyMembersSection(context, state, cubit)]),
                  const SizedBox(height: AppSpacing.xxl),
                  PrimaryButton(icon: Icons.arrow_forward_rounded, isLoading: state.isLoading, onPressed: () => cubit.submit(fieldsValid: _formKey.currentState?.validate() ?? false), text: 'Submit Form'),
                  const SizedBox(height: AppSpacing.xxl),
                ],
              ),
            ),
          ),
        );
      },
      listener: (context, state) {
        if (state.errorMessage != null) {
          context.showErrorSnackBar(state.errorMessage!);
        } else if (state.isSuccess) {
          context.showSuccessSnackBar('Form submitted successfully.');
        }
      },
      listenWhen: (previous, current) => previous.isSuccess != current.isSuccess || previous.errorMessage != current.errorMessage,
    ),
  );
}
