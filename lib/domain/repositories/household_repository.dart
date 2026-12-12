import 'package:dartz/dartz.dart';
import 'package:mmf/core/error/failure.dart';
import 'package:mmf/domain/entities/household.dart';

abstract interface class HouseholdRepository {
  Future<Either<Failure, List<Household>>> fetchHouseholds();
}
