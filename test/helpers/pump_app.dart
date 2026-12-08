import 'package:flutter_sdd_boilerplate/core/themes/app_theme.dart';
import 'package:flutter_sdd_boilerplate/generated/strings.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

extension PumpApp on WidgetTester {
  /// Monta [widget] com tema, i18n (pt-BR) e localizations do app.
  Future<void> pumpApp(Widget widget) async {
    LocaleSettings.setLocale(AppLocale.ptBr);
    await pumpWidget(
      TranslationProvider(
        child: MaterialApp(
          theme: AppTheme.light,
          locale: AppLocale.ptBr.flutterLocale,
          supportedLocales: AppLocaleUtils.supportedLocales,
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: widget,
        ),
      ),
    );
  }
}
