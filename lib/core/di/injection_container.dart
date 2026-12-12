import 'package:get_it/get_it.dart';
import 'package:mmf/core/config/supabase_config.dart';
import 'package:mmf/data/datasources/form_remote_data_source.dart';
import 'package:mmf/data/datasources/household_remote_data_source.dart';
import 'package:mmf/data/repositories/admin_auth_repository_impl.dart';
import 'package:mmf/data/repositories/form_repository_impl.dart';
import 'package:mmf/data/repositories/household_repository_impl.dart';
import 'package:mmf/domain/repositories/admin_auth_repository.dart';
import 'package:mmf/domain/repositories/form_repository.dart';
import 'package:mmf/domain/repositories/household_repository.dart';
import 'package:mmf/domain/usecases/submit_form.dart';
import 'package:mmf/presentation/cubits/admin_auth_cubit.dart';
import 'package:mmf/presentation/cubits/households_cubit.dart';
import 'package:mmf/presentation/cubits/main_form_cubit.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final serviceLocator = GetIt.instance;

Future<void> initDependencies() async {
  if (SupabaseConfig.url.isEmpty || SupabaseConfig.publishableKey.isEmpty) throw StateError('Supabase is not configured. Run with --dart-define-from-file=.env.json.');
  await Supabase.initialize(publishableKey: SupabaseConfig.publishableKey, url: SupabaseConfig.url);
  serviceLocator
    ..registerLazySingleton<SupabaseClient>(() => Supabase.instance.client)
    ..registerLazySingleton<FormRemoteDataSource>(() => FormRemoteDataSourceImpl(serviceLocator()))
    ..registerLazySingleton<HouseholdRemoteDataSource>(() => HouseholdRemoteDataSourceImpl(serviceLocator()))
    ..registerLazySingleton<FormRepository>(() => FormRepositoryImpl(serviceLocator()))
    ..registerLazySingleton<HouseholdRepository>(() => HouseholdRepositoryImpl(serviceLocator()))
    ..registerLazySingleton<AdminAuthRepository>(() => AdminAuthRepositoryImpl(serviceLocator()))
    ..registerLazySingleton(() => SubmitForm(serviceLocator()))
    ..registerFactory(() => MainFormCubit(serviceLocator()))
    ..registerFactory(() => AdminAuthCubit(serviceLocator()))
    ..registerFactory(() => HouseholdsCubit(serviceLocator()));
}
