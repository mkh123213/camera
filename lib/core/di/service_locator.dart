import 'package:corereusablepackage/corereusablepackage.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/apartments/data/data_source/apartment_remote_data_source.dart';
import '../../features/apartments/data/repos/apartment_repo.dart';
import '../../features/audit_log/data/data_source/audit_log_remote_data_source.dart';
import '../../features/audit_log/data/repos/audit_log_repo.dart';
import '../../features/auth/data/data_source/auth_remote_data_source.dart';
import '../../features/auth/data/repos/auth_repo.dart';
import '../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../features/cameras/data/data_source/camera_remote_data_source.dart';
import '../../features/cameras/data/data_source/camera_server_data_source.dart';
import '../../features/cameras/data/repos/camera_repo.dart';
import '../../features/projects/data/data_source/project_remote_data_source.dart';
import '../../features/projects/data/repos/project_repo.dart';
import '../../features/status_updates/data/data_source/status_update_remote_data_source.dart';
import '../../features/status_updates/data/repos/status_update_repo.dart';

final getIt = GetIt.instance;

Future<void> setupServiceLocator() async {
  final prefs = await SharedPreferences.getInstance();

  // Preferences
  getIt.registerLazySingleton(() => PreferencesLocalDataSource(prefs));
  getIt.registerLazySingleton(() => PreferencesRepo(getIt<PreferencesLocalDataSource>()));

  // Services
  getIt.registerLazySingleton(() => FirebaseAuthService());
  getIt.registerLazySingleton(() => FirestoreService());

  // Data Sources
  getIt.registerLazySingleton(
      () => AuthRemoteDataSource(getIt<FirebaseAuthService>(), getIt<FirestoreService>()));
  getIt.registerLazySingleton(() => ProjectRemoteDataSource(getIt<FirestoreService>()));
  getIt.registerLazySingleton(() => ApartmentRemoteDataSource(getIt<FirestoreService>()));
  getIt.registerLazySingleton(() => StatusUpdateRemoteDataSource(getIt<FirestoreService>()));
  getIt.registerLazySingleton(() => CameraRemoteDataSource(getIt<FirestoreService>()));
  getIt.registerLazySingleton(() => CameraServerDataSource(http.Client()));
  getIt.registerLazySingleton(() => AuditLogRemoteDataSource(getIt<FirestoreService>()));

  // Repos
  getIt.registerLazySingleton(() => AuthRepo(getIt<AuthRemoteDataSource>()));
  getIt.registerLazySingleton(() => ProjectRepo(getIt<ProjectRemoteDataSource>()));
  getIt.registerLazySingleton(() => ApartmentRepo(getIt<ApartmentRemoteDataSource>()));
  getIt.registerLazySingleton(() => StatusUpdateRepo(getIt<StatusUpdateRemoteDataSource>()));
  getIt.registerLazySingleton(() => CameraRepo(getIt<CameraRemoteDataSource>(), getIt<CameraServerDataSource>()));
  getIt.registerLazySingleton(() => AuditLogRepo(getIt<AuditLogRemoteDataSource>()));

  // Cubits
  getIt.registerLazySingleton(() => AuthCubit(getIt<AuthRepo>()));
  getIt.registerLazySingleton(() => AppPreferencesCubit(getIt<PreferencesRepo>()));
}
