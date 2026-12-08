import 'package:flutter_sdd_boilerplate/core/routes/app_route_observer.dart';
import 'package:flutter_sdd_boilerplate/core/services/analytics/analytics_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _RecordingAnalytics implements AnalyticsService {
  final List<String> screens = <String>[];

  @override
  Future<void> logEvent(String name, {Map<String, Object>? parameters}) async {}

  @override
  Future<void> logScreenView(String screenName) async =>
      screens.add(screenName);
}

void main() {
  testWidgets('registra screen_view no push e ao voltar', (
    WidgetTester tester,
  ) async {
    final _RecordingAnalytics analytics = _RecordingAnalytics();
    final GlobalKey<NavigatorState> navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navigator,
        navigatorObservers: <NavigatorObserver>[AppRouteObserver(analytics)],
        initialRoute: 'home',
        onGenerateRoute: (RouteSettings settings) => MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const SizedBox(),
        ),
      ),
    );

    navigator.currentState!.pushNamed('details');
    await tester.pumpAndSettle();
    navigator.currentState!.pop();
    await tester.pumpAndSettle();

    expect(analytics.screens, <String>['home', 'details', 'home']);
  });
}
