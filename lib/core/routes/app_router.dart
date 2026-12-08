import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_sdd_boilerplate/core/di/service_locator.dart';
import 'package:flutter_sdd_boilerplate/core/routes/app_route_observer.dart';
import 'package:flutter_sdd_boilerplate/core/routes/app_routes.dart';
import 'package:flutter_sdd_boilerplate/core/services/analytics/analytics_service.dart';
import 'package:flutter_sdd_boilerplate/home/presentation/home/bloc/home_bloc.dart';
import 'package:flutter_sdd_boilerplate/home/presentation/home/bloc/home_event.dart';
import 'package:flutter_sdd_boilerplate/home/presentation/home/home_page.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Composition root da navegação: um dos dois lugares onde `sl()` é
/// permitido (o outro é o service_locator.dart). Cada rota cria o seu Bloc no
/// `BlocProvider`, com as dependências por construtor.
GoRouter createAppRouter() {
  return GoRouter(
    initialLocation: AppRoutes.home,
    observers: <NavigatorObserver>[AppRouteObserver(sl<AnalyticsService>())],
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.home,
        name: AppRoutes.homeName,
        builder: (BuildContext context, GoRouterState state) =>
            BlocProvider<HomeBloc>(
              create: (_) => HomeBloc(sl())..add(const HomeStatusRequested()),
              child: const HomePage(),
            ),
      ),
    ],
  );
}
