import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mmf/core/di/injection_container.dart';
import 'package:mmf/core/theme/app_theme.dart';
import 'package:mmf/presentation/cubits/main_form_cubit.dart';
import 'package:mmf/presentation/pages/admin_page.dart';
import 'package:mmf/presentation/pages/mahalla_form_page.dart';

class App extends StatelessWidget {
  const App({super.key});

  static const String _adminRoute = '/admin';
  static const String _formRoute = '/';

  Route<void> _route(String? name) {
    final isAdmin = name == _adminRoute;
    return MaterialPageRoute<void>(builder: (_) => isAdmin ? const AdminPage() : const MahallaFormPage(), settings: RouteSettings(name: isAdmin ? _adminRoute : _formRoute));
  }

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => serviceLocator<MainFormCubit>(),
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateInitialRoutes: (name) => [_route(name)],
      onGenerateRoute: (settings) => _route(settings.name),
      scrollBehavior: const MaterialScrollBehavior().copyWith(scrollbars: false),
      theme: AppTheme.light,
      title: 'Mahalla Members Form',
    ),
  );
}
