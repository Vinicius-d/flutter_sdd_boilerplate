# Firebase

O boilerplate não depende do Firebase. Analytics, relatório de erros, Remote
Config e push ficam atrás de interfaces em `lib/core/services/`, com
implementações locais registradas no `service_locator.dart`:

| Interface             | Implementação padrão          | Implementação Firebase   |
| --------------------- | ----------------------------- | ------------------------ |
| `AnalyticsService`    | `DebugAnalyticsService`       | `FirebaseAnalyticsService` |
| `CrashReporter`       | `DebugCrashReporter`          | `CrashlyticsReporter`    |
| `RemoteConfigService` | `DefaultsRemoteConfigService` | `FirebaseRemoteConfigService` |

Como o resto do app só conhece as interfaces, ligar o Firebase troca três
registros no `service_locator.dart` e não toca em páginas, Blocs nem
repositórios. Ligar o Firebase exige SDD (afeta privacidade, flavors e
plataformas; ver o [roteador](../../development-strategies/README.md)).

## Passos

1. Crie um projeto Firebase por flavor (`dev` e `prod`) e registre os apps
   Android (`<applicationId>` e `<applicationId>.dev`) e iOS.
2. Gere a configuração com o FlutterFire CLI, uma vez por flavor:

   ```bash
   flutterfire configure --project=<projeto-dev> \
     --out=lib/core/config/firebase_options_dev.dart \
     --android-package-name=<applicationId>.dev
   flutterfire configure --project=<projeto-prod> \
     --out=lib/core/config/firebase_options_prod.dart \
     --android-package-name=<applicationId>
   ```

   No Android, coloque cada `google-services.json` em
   `android/app/src/<flavor>/`.
3. Adicione as dependências: `firebase_core`, `firebase_analytics`,
   `firebase_crashlytics`, `firebase_remote_config` (e `firebase_messaging` para
   push).
4. Inicialize no `bootstrap.dart`, antes de `configureDependencies`, com as
   opções do flavor (`Firebase.initializeApp(options: ...)`). Passe as opções
   pelo `Environment`, para o bootstrap continuar sem `if` por flavor.
5. Implemente as interfaces em `lib/core/services/<área>/firebase_*.dart` e
   troque os registros no `service_locator.dart`.

## Implementações de referência

```dart
class FirebaseAnalyticsService implements AnalyticsService {
  const FirebaseAnalyticsService(this._analytics);

  final FirebaseAnalytics _analytics;

  @override
  Future<void> logEvent(String name, {Map<String, Object>? parameters}) =>
      _analytics.logEvent(name: name, parameters: parameters);

  @override
  Future<void> logScreenView(String screenName) =>
      _analytics.logScreenView(screenName: screenName);
}

class CrashlyticsReporter implements CrashReporter {
  const CrashlyticsReporter(this._crashlytics);

  final FirebaseCrashlytics _crashlytics;

  @override
  Future<void> recordError(Object error, StackTrace? stack,
          {bool fatal = false}) =>
      _crashlytics.recordError(error, stack, fatal: fatal);
}

class FirebaseRemoteConfigService implements RemoteConfigService {
  const FirebaseRemoteConfigService(this._config);

  final FirebaseRemoteConfig _config;

  @override
  bool getBool(String key) => _config.getBool(key);

  @override
  String getString(String key) => _config.getString(key);
}
```

O Remote Config precisa de `setDefaults` com os mesmos padrões usados hoje no
`DefaultsRemoteConfigService` e de `fetchAndActivate` no bootstrap, com timeout:
o app instalado precisa funcionar quando o fetch falha.

## Regras

- Screen tracking continua automático pelo `AppRouteObserver`: telas não logam
  `screen_view`.
- Eventos em `lowercase_snake_case`, sem dados pessoais ou sensíveis nos
  parâmetros ([segurança](../security/security-policy.md)).
- Nos testes, use implementações falsas das interfaces (como em
  `test/core/routes/app_route_observer_test.dart`), nunca o SDK.
