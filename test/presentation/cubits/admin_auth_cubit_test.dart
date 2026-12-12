import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mmf/core/error/failure.dart';
import 'package:mmf/domain/repositories/admin_auth_repository.dart';
import 'package:mmf/presentation/cubits/admin_auth_cubit.dart';

class FakeAdminAuthRepository implements AdminAuthRepository {
  final List<String> signInEmails = <String>[];

  final StreamController<bool> changes = StreamController<bool>.broadcast();

  bool signedIn;

  Failure? failure;

  FakeAdminAuthRepository({this.signedIn = false, this.failure});

  @override
  bool get isSignedIn => signedIn;

  @override
  Stream<bool> get signedInChanges => changes.stream;

  @override
  Future<Either<Failure, void>> signIn({required String email, required String password}) async {
    signInEmails.add(email);
    if (failure != null) return Left<Failure, void>(failure!);
    signedIn = true;
    return const Right<Failure, void>(null);
  }

  @override
  Future<void> signOut() async {
    signedIn = false;
    changes.add(false);
  }
}

void main() {
  group('AdminAuthCubit', () {
    test('starts signed in when a session is restored', () {
      expect(AdminAuthCubit(FakeAdminAuthRepository(signedIn: true)).state.isSignedIn, isTrue);
    });

    test('signs in an admin', () async {
      final AdminAuthCubit cubit = AdminAuthCubit(FakeAdminAuthRepository());

      await cubit.signIn(email: 'admin@example.com', password: 'secret');

      expect(cubit.state.isSignedIn, isTrue);
      expect(cubit.state.errorMessage, isNull);
    });

    test('stays signed out and shows the reason when sign in fails', () async {
      final AdminAuthCubit cubit = AdminAuthCubit(FakeAdminAuthRepository(failure: const Failure('This account does not have admin access.')));

      await cubit.signIn(email: 'someone@example.com', password: 'secret');

      expect(cubit.state.isSignedIn, isFalse);
      expect(cubit.state.isLoading, isFalse);
      expect(cubit.state.errorMessage, 'This account does not have admin access.');
    });

    test('asks for both fields without calling the server', () async {
      final FakeAdminAuthRepository repository = FakeAdminAuthRepository();
      final AdminAuthCubit cubit = AdminAuthCubit(repository);

      await cubit.signIn(email: '  ', password: 'secret');

      expect(cubit.state.errorMessage, 'Please enter your email and password.');
      expect(repository.signInEmails, isEmpty);
    });

    test('signs out', () async {
      final AdminAuthCubit cubit = AdminAuthCubit(FakeAdminAuthRepository(signedIn: true));

      await cubit.signOut();

      expect(cubit.state.isSignedIn, isFalse);
    });

    test('returns to the login when the session ends elsewhere', () async {
      final FakeAdminAuthRepository repository = FakeAdminAuthRepository(signedIn: true);
      final AdminAuthCubit cubit = AdminAuthCubit(repository);

      repository.changes.add(false);
      await Future<void>.delayed(Duration.zero);

      expect(cubit.state.isSignedIn, isFalse);
    });
  });
}
