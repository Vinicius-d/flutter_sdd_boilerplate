import 'package:flutter/widgets.dart';
import 'package:flutter_sdd_boilerplate/core/services/analytics/analytics_service.dart';

/// Screen tracking automático: registra `screen_view` a cada rota exibida.
/// Telas não logam `screen_view` manualmente.
class AppRouteObserver extends RouteObserver<PageRoute<dynamic>> {
  AppRouteObserver(this._analytics);

  final AnalyticsService _analytics;

  void _sendScreenView(PageRoute<dynamic> route) {
    final String screenName = route.settings.name ?? '';
    if (screenName.isNotEmpty) _analytics.logScreenView(screenName);
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    if (route is PageRoute) _sendScreenView(route);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    if (newRoute is PageRoute) _sendScreenView(newRoute);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    if (previousRoute is PageRoute && route is PageRoute) {
      _sendScreenView(previousRoute);
    }
  }
}
