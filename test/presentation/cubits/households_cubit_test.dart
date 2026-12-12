import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mmf/core/error/failure.dart';
import 'package:mmf/domain/entities/family_member.dart';
import 'package:mmf/domain/entities/filter_criterion.dart';
import 'package:mmf/domain/entities/household.dart';
import 'package:mmf/domain/entities/household_filter.dart';
import 'package:mmf/domain/repositories/household_repository.dart';
import 'package:mmf/presentation/cubits/households_cubit.dart';
import 'package:mmf/presentation/cubits/households_state.dart';

class FakeHouseholdRepository implements HouseholdRepository {
  final Either<Failure, List<Household>> result;

  FakeHouseholdRepository(this.result);

  @override
  Future<Either<Failure, List<Household>>> fetchHouseholds() async => result;
}

void main() {
  Household household(String id, String route, List<FamilyMember> members) =>
      Household(familiesCount: 1, address: 'ADDRESS $id', admissionNo: '', id: id, ownership: 'OWN', refNo: 'KJM-$id', route: route, members: members, createdAt: DateTime(2026));

  final List<Household> households = <Household>[
    household('1', 'WALEWALA', const <FamilyMember>[FamilyMember(fullName: 'MOHAMED RIZWAN', gender: 'MALE', relationship: 'HEAD OF FAMILY'), FamilyMember(fullName: 'AYSHA RIZWAN', gender: 'FEMALE', relationship: 'DAUGHTER')]),
    household('2', 'GODELLA', const <FamilyMember>[FamilyMember(fullName: 'FATHIMA NAZEER', gender: 'FEMALE', relationship: 'HEAD OF FAMILY')]),
  ];

  Future<HouseholdsCubit> loadedCubit() async {
    final HouseholdsCubit cubit = HouseholdsCubit(FakeHouseholdRepository(Right<Failure, List<Household>>(households)));
    await cubit.load();
    return cubit;
  }

  group('HouseholdsCubit', () {
    test('shows every household and member after loading', () async {
      final HouseholdsCubit cubit = await loadedCubit();

      expect(cubit.state.isLoading, isFalse);
      expect(cubit.state.visibleHouseholds, households);
      expect(cubit.state.visibleMembers.length, 3);
      expect(cubit.state.maleCount, 1);
      expect(cubit.state.femaleCount, 2);
    });

    test('narrows households and members to the search', () async {
      final HouseholdsCubit cubit = await loadedCubit();

      cubit.search('aysha');

      expect(cubit.state.visibleHouseholds.map((household) => household.id), <String>['1']);
      expect(cubit.state.visibleMembers.map((entry) => entry.$2.fullName), <String>['AYSHA RIZWAN']);
    });

    test('applies filters and keeps them across a reload', () async {
      final HouseholdsCubit cubit = await loadedCubit();

      cubit.applyFilter(const HouseholdFilter(criteria: <FilterCriterion, String>{FilterCriterion.route: 'Godella'}));
      await cubit.load();

      expect(cubit.state.visibleHouseholds.map((household) => household.id), <String>['2']);
      expect(cubit.state.filter.criteria, <FilterCriterion, String>{FilterCriterion.route: 'Godella'});
    });

    test('clearing filters keeps the search', () async {
      final HouseholdsCubit cubit = await loadedCubit();

      cubit
        ..search('rizwan')
        ..applyFilter(const HouseholdFilter(query: 'rizwan', criteria: <FilterCriterion, String>{FilterCriterion.route: 'Godella'}))
        ..clearFilters();

      expect(cubit.state.filter, const HouseholdFilter(query: 'rizwan'));
      expect(cubit.state.visibleMembers.length, 2);
    });

    test('switches between the household and member views', () async {
      final HouseholdsCubit cubit = await loadedCubit();

      cubit.showView(HouseholdsView.members);

      expect(cubit.state.view, HouseholdsView.members);
    });

    test('reports a failed load and stops loading', () async {
      final HouseholdsCubit cubit = HouseholdsCubit(FakeHouseholdRepository(const Left<Failure, List<Household>>(Failure('Could not load households. Please try again.'))));

      await cubit.load();

      expect(cubit.state.errorMessage, 'Could not load households. Please try again.');
      expect(cubit.state.isLoading, isFalse);
      expect(cubit.state.visibleHouseholds, isEmpty);
    });
  });
}
