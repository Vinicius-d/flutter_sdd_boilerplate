import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_sdd_boilerplate/core/errors/failures.dart';
import 'package:flutter_sdd_boilerplate/home/domain/entity/app_status.dart';
import 'package:flutter_sdd_boilerplate/home/presentation/home/bloc/home_bloc.dart';
import 'package:flutter_sdd_boilerplate/home/presentation/home/bloc/home_event.dart';
import 'package:flutter_sdd_boilerplate/home/presentation/home/bloc/home_state.dart';
import 'package:flutter_sdd_boilerplate/home/presentation/home/home_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/pump_app.dart';

class _MockHomeBloc extends MockBloc<HomeEvent, HomeState>
    implements HomeBloc {}

void main() {
  late _MockHomeBloc bloc;

  setUp(() => bloc = _MockHomeBloc());

  Future<void> pump(WidgetTester tester, HomeState state) async {
    when(() => bloc.state).thenReturn(state);
    await tester.pumpApp(
      BlocProvider<HomeBloc>.value(value: bloc, child: const HomePage()),
    );
  }

  testWidgets('mostra o estado da API com textos do i18n', (
    WidgetTester tester,
  ) async {
    await pump(
      tester,
      const HomeState(
        status: HomeStatus.success,
        appStatus: AppStatus(status: 'ok', version: '1.2.3'),
      ),
    );

    expect(find.text('Status da API'), findsOneWidget);
    expect(find.text('Situação: ok'), findsOneWidget);
    expect(find.text('Versão: 1.2.3'), findsOneWidget);
  });

  testWidgets('falha de rede mostra a mensagem do i18n e tenta de novo', (
    WidgetTester tester,
  ) async {
    await pump(
      tester,
      const HomeState(
        status: HomeStatus.failure,
        failure: NetworkFailure(message: 'SocketException: detalhes técnicos'),
      ),
    );

    expect(find.textContaining('Sem conexão'), findsOneWidget);
    expect(find.textContaining('SocketException'), findsNothing);

    await tester.tap(find.text('Tentar novamente'));
    verify(() => bloc.add(const HomeStatusRequested())).called(1);
  });
}
