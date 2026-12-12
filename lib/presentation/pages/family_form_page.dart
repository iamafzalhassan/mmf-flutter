import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mmf/core/theme/app_spacing.dart';
import 'package:mmf/domain/entities/family_member.dart';
import 'package:mmf/domain/entities/form_options.dart';
import 'package:mmf/presentation/cubits/family_member_cubit.dart';
import 'package:mmf/presentation/cubits/main_form_cubit.dart';
import 'package:mmf/presentation/widgets/app_dropdown.dart';
import 'package:mmf/presentation/widgets/app_text_field.dart';
import 'package:mmf/presentation/widgets/back_circle_button.dart';
import 'package:mmf/presentation/widgets/checkbox_grid.dart';
import 'package:mmf/presentation/widgets/eyebrow_label.dart';
import 'package:mmf/presentation/widgets/field_grid.dart';
import 'package:mmf/presentation/widgets/page_title.dart';
import 'package:mmf/presentation/widgets/primary_button.dart';
import 'package:mmf/presentation/widgets/section_card.dart';
import 'package:mmf/presentation/widgets/snack_bars.dart';
import 'package:mmf/presentation/widgets/two_pane.dart';

class FamilyFormPage extends StatefulWidget {
  const FamilyFormPage({super.key, this.existingMember});

  final FamilyMember? existingMember;

  @override
  State<FamilyFormPage> createState() => _FamilyFormPageState();
}

class _FamilyFormPageState extends State<FamilyFormPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final FamilyMemberCubit _cubit = FamilyMemberCubit(widget.existingMember ?? const FamilyMember());

  bool get _isEditing => widget.existingMember != null;

  Widget _buildHeader(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.xxxl, top: AppSpacing.lg),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [const BackCircleButton(), const SizedBox(height: AppSpacing.xxl), const EyebrowLabel('Family Member Details'), const SizedBox(height: AppSpacing.md), PageTitle(_isEditing ? 'Edit Family Member' : 'Add Family Member')],
    ),
  );

  Widget _buildPersonalInfo(FamilyMember member) {
    final isHead = member.relationship == MainFormCubit.headOfFamily;
    return SectionCard(
      number: '01',
      title: 'Personal Information',
      children: [
        FieldGrid(
          children: [
            AppTextField(hintText: 'Enter full name', initialValue: member.fullName, isRequired: true, label: 'Full Name', onChanged: _cubit.updateName),
            AppDropdown(isRequired: true, items: FormOptions.genders, label: 'Gender', onChanged: _cubit.updateGender, value: member.gender),
            AppTextField(hintText: 'Enter age', initialValue: member.age, inputFormatters: [FilteringTextInputFormatter.digitsOnly], isRequired: true, keyboardType: TextInputType.number, label: 'Age', onChanged: _cubit.updateAge),
            AppTextField(
              hintText: 'Enter phone number',
              initialValue: member.mobile,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)],
              isRequired: isHead,
              keyboardType: TextInputType.phone,
              label: 'Mobile No',
              onChanged: _cubit.updateMobile,
              validator: (value) => isHead && (value?.isEmpty ?? true) ? 'Mobile number is required for Head of Family' : _phoneError(value, 'Invalid mobile number'),
            ),
            AppTextField(
              hintText: 'Enter WhatsApp number',
              initialValue: member.whatsappNo,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(10)],
              keyboardType: TextInputType.phone,
              label: 'WhatsApp No',
              onChanged: _cubit.updateWhatsappNo,
              validator: (value) => _phoneError(value, 'Invalid WhatsApp number'),
            ),
            AppTextField(hintText: 'Enter NIC', initialValue: member.nationalIdNo, label: 'National ID No', onChanged: _cubit.updateNic),
            AppDropdown(isRequired: true, items: FormOptions.statuses, label: 'Status', onChanged: _cubit.updateStatus, value: member.status),
            if (member.status == 'Working Only' || member.status == 'Studying and Working')
              AppTextField(hintText: 'Enter Occupation/Business', initialValue: member.occupation, isRequired: true, label: 'Occupation/Business', onChanged: _cubit.updateOccupation),
            AppDropdown(isRequired: true, items: FormOptions.civilStatuses, label: 'Civil Status', onChanged: _cubit.updateCivilStatus, value: member.civilStatus),
            AppDropdown(isRequired: true, items: FamilyMemberCubit.relationshipsFor(member.gender), label: 'Relationship to Head', onChanged: _cubit.updateRelationship, value: member.relationship),
          ],
        ),
      ],
    );
  }

  String? _phoneError(String? value, String message) => (value?.isNotEmpty ?? false) && (value!.length != 10 || !value.startsWith('07')) ? message : null;

  Widget _buildActionButtons(BuildContext context) => Row(
    children: [
      Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel'))),
      const SizedBox(width: AppSpacing.md),
      Expanded(
        child: PrimaryButton(
          icon: Icons.check_rounded,
          onPressed: () {
            if (_formKey.currentState?.validate() ?? false) {
              Navigator.pop(context, _cubit.state);
            } else {
              context.showErrorSnackBar('Please fill all required fields correctly.');
            }
          },
          text: _isEditing ? 'Update' : 'Add',
        ),
      ),
    ],
  );

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: BlocBuilder<FamilyMemberCubit, FamilyMember>(
      bloc: _cubit,
      builder:
          (context, member) => SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildHeader(context),
                  Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TwoPane(
                          leading: [_buildPersonalInfo(member)],
                          trailing: [
                            SectionCard(number: '02', title: 'Special Needs', children: [CheckboxGrid(items: FormOptions.specialNeeds, onChanged: _cubit.toggleSpecialNeeds, selectedItems: member.specialNeeds)]),
                            SectionCard(
                              number: '03',
                              title: 'School Education',
                              children: [
                                CheckboxGrid(items: FormOptions.schoolEducation, onChanged: _cubit.toggleSchoolEducation, selectedItems: member.schoolEducation),
                                if (member.schoolEducation.contains('A/L')) ...[
                                  const SizedBox(height: AppSpacing.lg),
                                  AppTextField(
                                    hintText: 'Enter A/L year (e.g. 2020)',
                                    initialValue: member.alYear,
                                    inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(4)],
                                    isRequired: true,
                                    keyboardType: TextInputType.number,
                                    label: 'A/L Year',
                                    onChanged: _cubit.updateAlYear,
                                    validator: (value) {
                                      if (value?.isEmpty ?? true) return 'A/L year is required';
                                      final year = int.tryParse(value!);
                                      return year == null || year < 1950 || year > DateTime.now().year + 1 ? 'Enter a valid year' : null;
                                    },
                                  ),
                                ],
                              ],
                            ),
                            SectionCard(
                              number: '04',
                              title: 'Professional Qualifications',
                              children: [
                                CheckboxGrid(items: FormOptions.professionalQualifications, onChanged: _cubit.toggleProfessionalQualification, selectedItems: member.professionalQualifications),
                                if (member.professionalQualifications.isNotEmpty) ...[
                                  const SizedBox(height: AppSpacing.lg),
                                  AppTextField(
                                    hintText: 'e.g. Diploma in Nursing, BSc in Psychology, Plumbing, Electrical',
                                    initialValue: member.professionalQualificationsDetails,
                                    isRequired: true,
                                    label: 'Qualification Details',
                                    onChanged: _cubit.updateProfessionalQualificationsDetails,
                                    validator: (value) => (value?.isEmpty ?? true) ? 'Please specify your qualifications' : null,
                                  ),
                                ],
                                if (member.professionalQualifications.contains(FamilyMemberCubit.vocationalCourse)) ...[
                                  const SizedBox(height: AppSpacing.lg),
                                  AppTextField(
                                    hintText: 'e.g. Plumbing, Electrical, Welding',
                                    initialValue: member.vocationalCourseDetails,
                                    isRequired: true,
                                    label: 'Vocational Course Details',
                                    onChanged: _cubit.updateVocationalCourseDetails,
                                    validator: (value) => (value?.isEmpty ?? true) ? 'Please specify your vocational course' : null,
                                  ),
                                ],
                              ],
                            ),
                            SectionCard(number: '05', title: 'Madarasa Education', children: [CheckboxGrid(items: FormOptions.madarasa, onChanged: _cubit.toggleMadarasa, selectedItems: member.madarasa)]),
                            SectionCard(number: '06', title: 'Ulama Qualifications', children: [CheckboxGrid(items: FamilyMemberCubit.ulamaFor(member.gender), onChanged: _cubit.toggleUlama, selectedItems: member.ulama)]),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xxl),
                        _buildActionButtons(context),
                        const SizedBox(height: AppSpacing.xxl),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
    ),
  );
}
