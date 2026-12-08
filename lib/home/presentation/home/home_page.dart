import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_sdd_boilerplate/core/commons/failure_message.dart';
import 'package:flutter_sdd_boilerplate/core/commons/widgets/error_view.dart';
import 'package:flutter_sdd_boilerplate/generated/strings.g.dart';
import 'package:flutter_sdd_boilerplate/home/presentation/home/bloc/home_bloc.dart';
import 'package:flutter_sdd_boilerplate/home/presentation/home/bloc/home_event.dart';
import 'package:flutter_sdd_boilerplate/home/presentation/home/bloc/home_state.dart';
import 'package:flutter_sdd_boilerplate/home/presentation/home/widgets/app_status_card.dart';
import 'package:material_ui/material_ui.dart';

/// Página de exemplo: lê o estado com `BlocBuilder` e dispara eventos; sem
/// regra de negócio nem acesso à API.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.t.home.title)),
      body: BlocBuilder<HomeBloc, HomeState>(
        builder: (BuildContext context, HomeState state) {
          return switch (state.status) {
            HomeStatus.initial || HomeStatus.loading => const Center(
              child: CircularProgressIndicator(),
            ),
            HomeStatus.failure => ErrorView(
              message: state.failure!.localized(context.t),
              onRetry: () =>
                  context.read<HomeBloc>().add(const HomeStatusRequested()),
            ),
            HomeStatus.success => ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[AppStatusCard(appStatus: state.appStatus!)],
            ),
          };
        },
      ),
    );
  }
}
