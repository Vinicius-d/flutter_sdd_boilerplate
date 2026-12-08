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
import '../../../helpers/text_scale_test_helper.dart';

class _MockHomeBloc extends MockBloc<HomeEvent, HomeState>
    implements HomeBloc {}

void main() {
  const Map<String, HomeState> states = <String, HomeState>{
    'sucesso': HomeState(
      status: HomeStatus.success,
      appStatus: AppStatus(status: 'ok', version: '1.2.3'),
    ),
    'falha': HomeState(
      status: HomeStatus.failure,
      failure: ApiFailure(message: 'erro', statusCode: 500),
    ),
  };

  for (final MapEntry<String, HomeState> entry in states.entries) {
    testWidgetsAtTextScales('HomePage (${entry.key}) não estoura', (
      WidgetTester tester,
      double scale,
    ) async {
      final _MockHomeBloc bloc = _MockHomeBloc();
      when(() => bloc.state).thenReturn(entry.value);

      await tester.pumpApp(
        BlocProvider<HomeBloc>.value(value: bloc, child: const HomePage()),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  }
}
