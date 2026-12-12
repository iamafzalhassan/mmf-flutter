import 'package:flutter_test/flutter_test.dart';
import 'package:mmf/domain/entities/household.dart';

void main() {
  final Map<String, dynamic> row = <String, dynamic>{
    'id': 'h1',
    'ref_no': 'KJM-123456',
    'admission_no': 'A1',
    'address': 'NO 12, MAIN STREET',
    'route': 'WALEWALA',
    'ownership': 'OWN',
    'families_count': 2,
    'created_at': '2026-12-12T08:30:00+00:00',
    'family_members': <Map<String, dynamic>>[
      <String, dynamic>{
        'full_name': 'MOHAMED RIZWAN',
        'gender': 'MALE',
        'age': 42,
        'relationship': 'HEAD OF FAMILY',
        'school_education': <String>['O/L', 'A/L'],
        'al_year': '2002',
      },
      <String, dynamic>{'full_name': 'FATHIMA RIZWAN', 'gender': 'FEMALE', 'age': null, 'relationship': 'SPOUSE', 'special_needs': <String>[]},
    ],
  };

  group('Household.fromJson', () {
    test('reads household columns', () {
      final Household household = Household.fromJson(row);

      expect(household.id, 'h1');
      expect(household.refNo, 'KJM-123456');
      expect(household.familiesCount, 2);
      expect(household.createdAt, DateTime.utc(2026, 12, 12, 8, 30).toLocal());
    });

    test('reads embedded members with their list answers', () {
      final Household household = Household.fromJson(row);

      expect(household.members.map((member) => member.fullName), <String>['MOHAMED RIZWAN', 'FATHIMA RIZWAN']);
      expect(household.members.first.age, '42');
      expect(household.members.first.schoolEducation, <String>['O/L', 'A/L']);
      expect(household.members.last.age, '');
      expect(household.members.last.ulama, isEmpty);
    });

    test('counts genders and finds the head of family', () {
      final Household household = Household.fromJson(row);

      expect(household.maleCount, 1);
      expect(household.femaleCount, 1);
      expect(household.head?.fullName, 'MOHAMED RIZWAN');
    });
  });
}
