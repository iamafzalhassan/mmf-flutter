import 'package:dartz/dartz.dart';
import 'package:mmf/core/error/failure.dart';

abstract interface class AdminAuthRepository {
  bool get isSignedIn;

  Stream<bool> get signedInChanges;

  Future<Either<Failure, void>> signIn({required String email, required String password});

  Future<void> signOut();
}
