import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mmf/domain/repositories/admin_auth_repository.dart';
import 'package:mmf/presentation/cubits/admin_auth_state.dart';

class AdminAuthCubit extends Cubit<AdminAuthState> {
  final AdminAuthRepository _repository;

  late final StreamSubscription<bool> _subscription;

  AdminAuthCubit(this._repository) : super(AdminAuthState(isSignedIn: _repository.isSignedIn)) {
    _subscription = _repository.signedInChanges.listen(_onSignedInChanged);
  }

  Future<void> signIn({required String email, required String password}) async {
    if (email.trim().isEmpty || password.isEmpty) return emit(AdminAuthState(errorMessage: 'Please enter your email and password.', isSignedIn: state.isSignedIn));
    emit(const AdminAuthState(isLoading: true));
    final result = await _repository.signIn(email: email, password: password);
    emit(result.fold((failure) => AdminAuthState(errorMessage: failure.message), (_) => const AdminAuthState(isSignedIn: true)));
  }

  Future<void> signOut() async {
    await _repository.signOut();
    emit(const AdminAuthState());
  }

  void _onSignedInChanged(bool isSignedIn) {
    if (!isSignedIn && state.isSignedIn && !state.isLoading) emit(const AdminAuthState());
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
