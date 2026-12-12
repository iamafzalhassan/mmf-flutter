import 'package:mmf/domain/entities/family_member.dart';
import 'package:mmf/domain/entities/form_options.dart';

class Household {
  static const String female = 'FEMALE';
  static const String male = 'MALE';

  final int familiesCount;

  final String address;
  final String admissionNo;
  final String id;
  final String ownership;
  final String refNo;
  final String route;

  final List<FamilyMember> members;

  final DateTime createdAt;

  const Household({required this.familiesCount, required this.address, required this.admissionNo, required this.id, required this.ownership, required this.refNo, required this.route, required this.members, required this.createdAt});

  factory Household.fromJson(Map<String, dynamic> json) => Household(
    familiesCount: int.tryParse(json['families_count']?.toString() ?? '') ?? 0,
    address: json['address']?.toString() ?? '',
    admissionNo: json['admission_no']?.toString() ?? '',
    id: json['id']?.toString() ?? '',
    ownership: json['ownership']?.toString() ?? '',
    refNo: json['ref_no']?.toString() ?? '',
    route: json['route']?.toString() ?? '',
    members: [for (final row in json['family_members'] as List? ?? const []) FamilyMember.fromJson(Map<String, dynamic>.from(row as Map))],
    createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '')?.toLocal() ?? DateTime.fromMillisecondsSinceEpoch(0),
  );

  int get femaleCount => members.where((member) => member.gender.toUpperCase() == female).length;
  int get maleCount => members.where((member) => member.gender.toUpperCase() == male).length;

  FamilyMember? get head => members.where((member) => member.relationship.toUpperCase() == FormOptions.headOfFamily.toUpperCase()).firstOrNull;
}
