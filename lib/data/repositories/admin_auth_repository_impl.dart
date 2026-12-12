import 'package:dartz/dartz.dart';
import 'package:mmf/core/error/failure.dart';
import 'package:mmf/domain/repositories/admin_auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminAuthRepositoryImpl implements AdminAuthRepository {
  final SupabaseClient _client;

  AdminAuthRepositoryImpl(this._client);

  @override
  bool get isSignedIn => _client.auth.currentSession != null;

  @override
  Stream<bool> get signedInChanges => _client.auth.onAuthStateChange.map((state) => state.session != null);

  @override
  Future<Either<Failure, void>> signIn({required String email, required String password}) async {
    try {
      await _client.auth.signInWithPassword(email: email.trim(), password: password);
      if (await _client.rpc<bool>('is_admin') == true) return const Right(null);
      await _client.auth.signOut();
      return const Left(Failure('This account does not have admin access.'));
    } on AuthException catch (e) {
      return Left(Failure(e.message));
    } catch (_) {
      return const Left(Failure('Sign in failed. Please try again.'));
    }
  }

  @override
  Future<void> signOut() => _client.auth.signOut();
}
