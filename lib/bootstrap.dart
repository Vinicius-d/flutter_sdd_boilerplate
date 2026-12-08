import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_sdd_boilerplate/app.dart';
import 'package:flutter_sdd_boilerplate/core/config/environment.dart';
import 'package:flutter_sdd_boilerplate/core/di/service_locator.dart';
import 'package:flutter_sdd_boilerplate/core/routes/app_router.dart';
import 'package:flutter_sdd_boilerplate/core/services/crash/crash_reporter.dart';
import 'package:flutter_sdd_boilerplate/generated/strings.g.dart';
import 'package:material_ui/material_ui.dart';

/// Inicialização comum a todos os flavors.
Future<void> bootstrap(Environment environment) async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load();
  await LocaleSettings.useDeviceLocale();
  await configureDependencies(environment);

  final CrashReporter crashReporter = sl<CrashReporter>();
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    crashReporter.recordError(details.exception, details.stack, fatal: true);
  };
  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    crashReporter.recordError(error, stack, fatal: true);
    return true;
  };

  runApp(
    TranslationProvider(
      child: App(environment: environment, router: createAppRouter()),
    ),
  );
}
