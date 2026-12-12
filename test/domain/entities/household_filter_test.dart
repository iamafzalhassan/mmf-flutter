import 'package:flutter_test/flutter_test.dart';
import 'package:mmf/domain/entities/family_member.dart';
import 'package:mmf/domain/entities/filter_criterion.dart';
import 'package:mmf/domain/entities/household.dart';
import 'package:mmf/domain/entities/household_filter.dart';

void main() {
  const FamilyMember head = FamilyMember(age: '42', fullName: 'MOHAMED RIZWAN', gender: 'MALE', mobile: '0771234567', nationalIdNo: '198412345678', relationship: 'HEAD OF FAMILY', schoolEducation: <String>['O/L']);
  const FamilyMember daughter = FamilyMember(age: '19', fullName: 'AYSHA RIZWAN', gender: 'FEMALE', relationship: 'DAUGHTER', schoolEducation: <String>['O/L', 'A/L']);
  final Household household = Household(
    familiesCount: 1,
    address: 'NO 12, MAIN STREET',
    admissionNo: 'A1',
    id: 'h1',
    ownership: 'OWN',
    refNo: 'KJM-123456',
    route: 'WALEWALA',
    members: const <FamilyMember>[head, daughter],
    createdAt: DateTime(2026),
  );

  group('HouseholdFilter search', () {
    test('matches every member when empty', () {
      expect(const HouseholdFilter().matchesMember(household, head), isTrue);
      expect(const HouseholdFilter().matchesMember(household, daughter), isTrue);
    });

    test('matches member name, phone and NIC regardless of case', () {
      expect(const HouseholdFilter(query: 'aysha').matchesMember(household, daughter), isTrue);
      expect(const HouseholdFilter(query: 'aysha').matchesMember(household, head), isFalse);
      expect(const HouseholdFilter(query: '0771234567').matchesMember(household, head), isTrue);
      expect(const HouseholdFilter(query: '19841234').matchesMember(household, head), isTrue);
    });

    test('matches every member of a household found by reference number or address', () {
      expect(const HouseholdFilter(query: 'kjm-123456').matchesMember(household, daughter), isTrue);
      expect(const HouseholdFilter(query: 'main street').matchesMember(household, head), isTrue);
    });
  });

  group('HouseholdFilter criteria', () {
    test('compares single answers against form options regardless of case', () {
      expect(const HouseholdFilter(criteria: <FilterCriterion, String>{FilterCriterion.gender: 'Female'}).matchesMember(household, daughter), isTrue);
      expect(const HouseholdFilter(criteria: <FilterCriterion, String>{FilterCriterion.gender: 'Female'}).matchesMember(household, head), isFalse);
      expect(const HouseholdFilter(criteria: <FilterCriterion, String>{FilterCriterion.relationship: 'Head of Family'}).matchesMember(household, head), isTrue);
    });

    test('checks list answers for the chosen option', () {
      const HouseholdFilter filter = HouseholdFilter(criteria: <FilterCriterion, String>{FilterCriterion.schoolEducation: 'A/L'});

      expect(filter.matchesMember(household, daughter), isTrue);
      expect(filter.matchesMember(household, head), isFalse);
    });

    test('applies household criteria to every member', () {
      expect(const HouseholdFilter(criteria: <FilterCriterion, String>{FilterCriterion.route: 'Walewala'}).matchesMember(household, daughter), isTrue);
      expect(const HouseholdFilter(criteria: <FilterCriterion, String>{FilterCriterion.ownership: 'Rent'}).matchesMember(household, head), isFalse);
    });

    test('requires one member to meet every criterion at once', () {
      const HouseholdFilter filter = HouseholdFilter(criteria: <FilterCriterion, String>{FilterCriterion.gender: 'Male', FilterCriterion.schoolEducation: 'A/L'});

      expect(filter.matchesHousehold(household), isFalse);
    });

    test('keeps a household when any member matches', () {
      expect(const HouseholdFilter(criteria: <FilterCriterion, String>{FilterCriterion.schoolEducation: 'A/L'}).matchesHousehold(household), isTrue);
    });
  });

  group('HouseholdFilter ages', () {
    test('keeps members inside the inclusive range', () {
      const HouseholdFilter filter = HouseholdFilter(maxAge: 42, minAge: 19);

      expect(filter.matchesMember(household, head), isTrue);
      expect(filter.matchesMember(household, daughter), isTrue);
      expect(const HouseholdFilter(minAge: 20).matchesMember(household, daughter), isFalse);
      expect(const HouseholdFilter(maxAge: 41).matchesMember(household, head), isFalse);
    });

    test('drops members with no age once an age limit is set', () {
      expect(const HouseholdFilter(minAge: 0).matchesMember(household, const FamilyMember(fullName: 'NO AGE')), isFalse);
    });
  });

  group('HouseholdFilter changes', () {
    test('counts criteria and age limits but not the search text', () {
      expect(const HouseholdFilter(minAge: 18, query: 'x', criteria: <FilterCriterion, String>{FilterCriterion.route: 'Walewala'}).activeCount, 2);
    });

    test('clearing keeps the search text', () {
      expect(const HouseholdFilter(minAge: 18, query: 'rizwan', criteria: <FilterCriterion, String>{FilterCriterion.route: 'Walewala'}).cleared(), const HouseholdFilter(query: 'rizwan'));
    });

    test('a new search keeps the filters', () {
      expect(
        const HouseholdFilter(minAge: 18, criteria: <FilterCriterion, String>{FilterCriterion.route: 'Walewala'}).withQuery('aysha'),
        const HouseholdFilter(minAge: 18, query: 'aysha', criteria: <FilterCriterion, String>{FilterCriterion.route: 'Walewala'}),
      );
    });
  });
}
