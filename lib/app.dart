import 'package:flutter_sdd_boilerplate/core/config/environment.dart';
import 'package:flutter_sdd_boilerplate/core/themes/app_theme.dart';
import 'package:flutter_sdd_boilerplate/generated/strings.g.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class App extends StatelessWidget {
  const App({super.key, required this.environment, required this.router});

  final Environment environment;
  final GoRouter router;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: router,
      onGenerateTitle: (BuildContext context) => context.t.common.appName,
      locale: TranslationProvider.of(context).flutterLocale,
      supportedLocales: AppLocaleUtils.supportedLocales,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      debugShowCheckedModeBanner: environment.isDev,
    );
  }
}
