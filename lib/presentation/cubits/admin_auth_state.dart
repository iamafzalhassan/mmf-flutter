import 'package:equatable/equatable.dart';

class AdminAuthState extends Equatable {
  final bool isLoading;
  final bool isSignedIn;

  final String? errorMessage;

  const AdminAuthState({this.isLoading = false, this.isSignedIn = false, this.errorMessage});

  @override
  List<Object?> get props => [isLoading, isSignedIn, errorMessage];
}
