import 'package:dartz/dartz.dart';
import 'package:mmf/core/error/failure.dart';
import 'package:mmf/core/error/server_exception.dart';
import 'package:mmf/data/datasources/household_remote_data_source.dart';
import 'package:mmf/domain/entities/household.dart';
import 'package:mmf/domain/repositories/household_repository.dart';

class HouseholdRepositoryImpl implements HouseholdRepository {
  final HouseholdRemoteDataSource _remoteDataSource;

  HouseholdRepositoryImpl(this._remoteDataSource);

  @override
  Future<Either<Failure, List<Household>>> fetchHouseholds() async {
    try {
      return Right(await _remoteDataSource.fetchHouseholds());
    } on ServerException catch (e) {
      return Left(Failure(e.message));
    } catch (_) {
      return const Left(Failure('Could not load households. Please try again.'));
    }
  }
}
