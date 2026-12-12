import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mmf/core/di/injection_container.dart';
import 'package:mmf/presentation/cubits/admin_auth_cubit.dart';
import 'package:mmf/presentation/cubits/admin_auth_state.dart';
import 'package:mmf/presentation/cubits/households_cubit.dart';
import 'package:mmf/presentation/pages/admin_dashboard_page.dart';
import 'package:mmf/presentation/pages/admin_login_page.dart';

class AdminPage extends StatelessWidget {
  const AdminPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => serviceLocator<AdminAuthCubit>(),
    child: BlocBuilder<AdminAuthCubit, AdminAuthState>(
      buildWhen: (previous, current) => previous.isSignedIn != current.isSignedIn,
      builder: (context, state) => state.isSignedIn ? BlocProvider(create: (_) => serviceLocator<HouseholdsCubit>()..load(), child: const AdminDashboardPage()) : const AdminLoginPage(),
    ),
  );
}
