import 'package:equatable/equatable.dart';
import 'package:mmf/domain/entities/family_member.dart';
import 'package:mmf/domain/entities/household.dart';
import 'package:mmf/domain/entities/household_filter.dart';

enum HouseholdsView { households, members }

class HouseholdsState extends Equatable {
  final bool isLoading;

  final String? errorMessage;

  final List<(Household, FamilyMember)> visibleMembers;
  final List<Household> households;
  final List<Household> visibleHouseholds;

  final HouseholdFilter filter;

  final HouseholdsView view;

  const HouseholdsState({
    this.isLoading = false,
    this.errorMessage,
    this.visibleMembers = const [],
    this.households = const [],
    this.visibleHouseholds = const [],
    this.filter = const HouseholdFilter(),
    this.view = HouseholdsView.households,
  });

  int get femaleCount => visibleMembers.where((entry) => entry.$2.gender.toUpperCase() == Household.female).length;
  int get maleCount => visibleMembers.where((entry) => entry.$2.gender.toUpperCase() == Household.male).length;

  HouseholdsState copyWith({bool? isLoading, String? errorMessage, List<(Household, FamilyMember)>? visibleMembers, List<Household>? households, List<Household>? visibleHouseholds, HouseholdFilter? filter, HouseholdsView? view}) =>
      HouseholdsState(
        isLoading: isLoading ?? this.isLoading,
        errorMessage: errorMessage,
        visibleMembers: visibleMembers ?? this.visibleMembers,
        households: households ?? this.households,
        visibleHouseholds: visibleHouseholds ?? this.visibleHouseholds,
        filter: filter ?? this.filter,
        view: view ?? this.view,
      );

  @override
  List<Object?> get props => [isLoading, errorMessage, visibleMembers, households, visibleHouseholds, filter, view];
}
