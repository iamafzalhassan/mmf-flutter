import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mmf/domain/entities/family_member.dart';
import 'package:mmf/domain/entities/form_options.dart';
import 'package:mmf/domain/entities/main_form.dart';
import 'package:mmf/domain/usecases/submit_form.dart';
import 'package:mmf/presentation/cubits/main_form_state.dart';

class MainFormCubit extends Cubit<MainFormState> {
  static const String headOfFamily = FormOptions.headOfFamily;

  final SubmitForm _submitForm;

  MainFormCubit(this._submitForm) : super(MainFormState(refNo: _newRefNo()));

  bool addFamilyMember(FamilyMember member) {
    if (_isSecondHead(member)) return false;
    emit(state.copyWith(familyMembers: [...state.familyMembers, member]));
    return true;
  }

  void removeFamilyMember(int index) => emit(
    state.copyWith(
      familyMembers: [
        for (final (i, member) in state.familyMembers.indexed)
          if (i != index) member,
      ],
    ),
  );

  void startNewForm() => emit(MainFormState(refNo: _newRefNo()));

  Future<void> submit({required bool fieldsValid}) async {
    if (state.familyMembers.isEmpty) return _reportError('Please add at least one family member.');
    if (!hasExistingHead()) return _reportError('Please designate one member as Head of Family.');
    if (!fieldsValid) return;
    emit(state.copyWith(isLoading: true, isSuccess: false));
    final result = await _submitForm(
      MainForm(address: state.address, admissionNo: state.admissionNo, familiesCount: state.familiesCount, ownership: state.ownership, refNo: state.refNo, route: state.route, familyMembers: state.familyMembers),
    );
    result.fold((failure) => emit(state.copyWith(errorMessage: failure.message, isLoading: false)), (_) => emit(MainFormState(isSuccess: true, refNo: state.refNo)));
  }

  bool hasExistingHead({int? excludeIndex}) => state.familyMembers.indexed.any((entry) => entry.$1 != excludeIndex && entry.$2.relationship == headOfFamily);

  void updateAddress(String value) => emit(state.copyWith(address: value));

  void updateAdmissionNo(String value) => emit(state.copyWith(admissionNo: value));

  void updateFamiliesCount(String value) => emit(state.copyWith(familiesCount: value));

  bool updateFamilyMember(int index, FamilyMember member) {
    if (_isSecondHead(member, index)) return false;
    emit(state.copyWith(familyMembers: [for (final (i, old) in state.familyMembers.indexed) i == index ? member : old]));
    return true;
  }

  void updateOwnership(String value) => emit(state.copyWith(ownership: value));

  void updateRoute(String value) => emit(state.copyWith(route: value));

  static String _newRefNo() => 'KJM-${DateTime.now().millisecondsSinceEpoch.toRadixString(36).toUpperCase()}${Random().nextInt(1296).toRadixString(36).padLeft(2, '0').toUpperCase()}';

  void _reportError(String message) {
    emit(state.copyWith());
    emit(state.copyWith(errorMessage: message));
  }

  bool _isSecondHead(FamilyMember member, [int? excludeIndex]) => member.relationship == headOfFamily && hasExistingHead(excludeIndex: excludeIndex);
}
