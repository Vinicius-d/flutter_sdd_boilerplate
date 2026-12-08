/// Flavors do app. Cada um tem entrypoint próprio (`lib/main_<flavor>.dart`) e
/// productFlavor no Android (`android/app/build.gradle.kts`).
enum Flavor { dev, prod }

/// Configuração do ambiente, injetada por construtor a partir do entrypoint.
class Environment {
  const Environment({required this.flavor, required this.apiBaseUrl});

  /// `--dart-define=API_BASE_URL=...` sobrescreve a URL do flavor (backend
  /// local, por exemplo), sem criar outro entrypoint.
  factory Environment.dev() => const Environment(
    flavor: Flavor.dev,
    apiBaseUrl: String.fromEnvironment(
      'API_BASE_URL',
      // TODO(bootstrap): URL da API de desenvolvimento.
      defaultValue: 'https://api.dev.example.com',
    ),
  );

  factory Environment.prod() => const Environment(
    flavor: Flavor.prod,
    apiBaseUrl: String.fromEnvironment(
      'API_BASE_URL',
      // TODO(bootstrap): URL da API de produção.
      defaultValue: 'https://api.example.com',
    ),
  );

  final Flavor flavor;
  final String apiBaseUrl;

  bool get isDev => flavor == Flavor.dev;
}
