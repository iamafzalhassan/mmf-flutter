import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mmf/domain/entities/household.dart';
import 'package:mmf/domain/entities/household_filter.dart';
import 'package:mmf/domain/repositories/household_repository.dart';
import 'package:mmf/presentation/cubits/households_state.dart';

class HouseholdsCubit extends Cubit<HouseholdsState> {
  final HouseholdRepository _repository;

  HouseholdsCubit(this._repository) : super(const HouseholdsState());

  void applyFilter(HouseholdFilter filter) => _emitFiltered(state.households, filter);

  void clearFilters() => _emitFiltered(state.households, state.filter.cleared());

  Future<void> load() async {
    emit(state.copyWith(isLoading: true));
    final result = await _repository.fetchHouseholds();
    result.fold((failure) => emit(state.copyWith(errorMessage: failure.message, isLoading: false)), (households) => _emitFiltered(households, state.filter));
  }

  void search(String query) => _emitFiltered(state.households, state.filter.withQuery(query));

  void showView(HouseholdsView view) => emit(state.copyWith(view: view));

  void _emitFiltered(List<Household> households, HouseholdFilter filter) => emit(
    state.copyWith(
      filter: filter,
      households: households,
      isLoading: false,
      visibleHouseholds: households.where(filter.matchesHousehold).toList(),
      visibleMembers: [
        for (final household in households)
          for (final member in household.members)
            if (filter.matchesMember(household, member)) (household, member),
      ],
    ),
  );
}
