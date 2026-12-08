import 'package:flutter/foundation.dart';

/// Analytics atrás de interface: o app nunca depende do SDK diretamente.
/// Eventos em `lowercase_snake_case` (GA4), sem dados pessoais ou sensíveis
/// nos parâmetros (security-policy.md). A implementação Firebase está em
/// docs/development-context/integrations/firebase.md.
abstract class AnalyticsService {
  Future<void> logEvent(String name, {Map<String, Object>? parameters});

  Future<void> logScreenView(String screenName);
}

/// Implementação padrão até o Firebase ser configurado: só registra no
/// console em debug.
class DebugAnalyticsService implements AnalyticsService {
  const DebugAnalyticsService();

  @override
  Future<void> logEvent(String name, {Map<String, Object>? parameters}) async {
    debugPrint('[analytics] $name ${parameters ?? <String, Object>{}}');
  }

  @override
  Future<void> logScreenView(String screenName) async {
    debugPrint('[analytics] screen_view $screenName');
  }
}
