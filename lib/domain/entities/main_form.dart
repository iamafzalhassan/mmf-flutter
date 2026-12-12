import 'package:mmf/core/utils/data_sanitizer.dart';
import 'package:mmf/domain/entities/family_member.dart';

class MainForm {
  final String address;
  final String admissionNo;
  final String familiesCount;
  final String ownership;
  final String refNo;
  final String route;

  final List<FamilyMember> familyMembers;

  MainForm({required this.address, required this.admissionNo, required this.familiesCount, required this.ownership, required this.refNo, required this.route, required this.familyMembers});

  Map<String, dynamic> toJson() => {
    'address': DataSanitizer.sanitizeAddress(address),
    'admission_no': DataSanitizer.sanitizeAdmissionNo(admissionNo),
    'families_count': DataSanitizer.sanitizeDigits(familiesCount),
    'ownership': DataSanitizer.sanitizeString(ownership),
    'ref_no': DataSanitizer.sanitizeString(refNo),
    'route': DataSanitizer.sanitizeString(route),
    'family_members': familyMembers.map((m) => m.toJson()).toList(),
  };
}
