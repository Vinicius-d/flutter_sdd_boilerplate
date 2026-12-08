import 'package:flutter_sdd_boilerplate/core/api/app_api_factory.dart';
import 'package:flutter_sdd_boilerplate/core/api/auth_token_interceptor.dart';
import 'package:flutter_sdd_boilerplate/core/api/generated/app_api.dart';
import 'package:flutter_sdd_boilerplate/core/config/environment.dart';
import 'package:flutter_sdd_boilerplate/core/services/analytics/analytics_service.dart';
import 'package:flutter_sdd_boilerplate/core/services/crash/crash_reporter.dart';
import 'package:flutter_sdd_boilerplate/core/services/remote_config/remote_config_service.dart';
import 'package:flutter_sdd_boilerplate/home/data/data_source/app_status_remote_data_source.dart';
import 'package:flutter_sdd_boilerplate/home/data/repo/app_status_repo_impl.dart';
import 'package:flutter_sdd_boilerplate/home/domain/repo/app_status_repo.dart';
import 'package:flutter_sdd_boilerplate/home/domain/usecases/get_app_status.dart';
import 'package:get_it/get_it.dart';

/// Service locator: usado somente aqui (registro), no app_router.dart
/// (criação dos Blocs) e no bootstrap.dart (inicialização). Páginas, Blocs,
/// use cases e repositórios recebem as dependências por construtor. O gate
/// `architecture` verifica essa regra.
final GetIt sl = GetIt.instance;

Future<void> configureDependencies(Environment environment) async {
  _registerCore(environment);
  _registerHome();
}

void _registerCore(Environment environment) {
  sl
    ..registerSingleton<Environment>(environment)
    // Troque pelas implementações Firebase ao configurar o projeto
    // (docs/development-context/integrations/firebase.md).
    ..registerLazySingleton<AnalyticsService>(
      () => const DebugAnalyticsService(),
    )
    ..registerLazySingleton<CrashReporter>(() => const DebugCrashReporter())
    ..registerLazySingleton<RemoteConfigService>(
      () => const DefaultsRemoteConfigService(<String, Object>{}),
    )
    ..registerLazySingleton<AccessTokenProvider>(
      () => const NoAccessTokenProvider(),
    )
    ..registerLazySingleton<AppApi>(
      () => createAppApi(environment: sl(), tokens: sl()),
    );
}

void _registerHome() {
  sl
    ..registerLazySingleton<AppStatusRemoteDataSource>(
      () => AppStatusRemoteDataSourceImpl(sl<AppApi>().appStatus),
    )
    ..registerLazySingleton<AppStatusRepo>(() => AppStatusRepoImpl(sl()))
    ..registerLazySingleton<GetAppStatus>(() => GetAppStatus(sl()));
}
