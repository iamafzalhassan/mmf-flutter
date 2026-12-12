import 'package:equatable/equatable.dart';
import 'package:mmf/domain/entities/family_member.dart';
import 'package:mmf/domain/entities/filter_criterion.dart';
import 'package:mmf/domain/entities/household.dart';

class HouseholdFilter extends Equatable {
  final int? maxAge;
  final int? minAge;

  final String query;

  final Map<FilterCriterion, String> criteria;

  const HouseholdFilter({this.maxAge, this.minAge, this.query = '', this.criteria = const {}});

  int get activeCount => criteria.length + (maxAge == null ? 0 : 1) + (minAge == null ? 0 : 1);

  HouseholdFilter cleared() => HouseholdFilter(query: query);

  bool matchesHousehold(Household household) => household.members.any((member) => matchesMember(household, member));

  bool matchesMember(Household household, FamilyMember member) => _matchesCriteria(household, member) && _matchesAge(member) && _matchesQuery(household, member);

  HouseholdFilter withQuery(String value) => HouseholdFilter(maxAge: maxAge, minAge: minAge, query: value, criteria: criteria);

  bool _matchesCriteria(Household household, FamilyMember member) => criteria.entries.every(
    (entry) => switch (entry.key) {
      FilterCriterion.civilStatus => _same(member.civilStatus, entry.value),
      FilterCriterion.gender => _same(member.gender, entry.value),
      FilterCriterion.madarasa => _includes(member.madarasa, entry.value),
      FilterCriterion.ownership => _same(household.ownership, entry.value),
      FilterCriterion.qualification => _includes(member.professionalQualifications, entry.value),
      FilterCriterion.relationship => _same(member.relationship, entry.value),
      FilterCriterion.route => _same(household.route, entry.value),
      FilterCriterion.schoolEducation => _includes(member.schoolEducation, entry.value),
      FilterCriterion.specialNeed => _includes(member.specialNeeds, entry.value),
      FilterCriterion.status => _same(member.status, entry.value),
      FilterCriterion.ulama => _includes(member.ulama, entry.value),
    },
  );

  bool _includes(List<String> values, String expected) => values.any((value) => _same(value, expected));

  bool _same(String value, String expected) => value.trim().toUpperCase() == expected.trim().toUpperCase();

  bool _matchesAge(FamilyMember member) {
    if (minAge == null && maxAge == null) return true;
    final age = int.tryParse(member.age);
    return age != null && (minAge == null || age >= minAge!) && (maxAge == null || age <= maxAge!);
  }

  bool _matchesQuery(Household household, FamilyMember member) {
    final needle = query.trim().toUpperCase();
    if (needle.isEmpty) return true;
    return [household.refNo, household.admissionNo, household.address, member.fullName, member.mobile, member.whatsappNo, member.nationalIdNo].any((value) => value.toUpperCase().contains(needle));
  }

  @override
  List<Object?> get props => [maxAge, minAge, query, criteria];
}
