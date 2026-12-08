import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_sdd_boilerplate/core/errors/failures.dart';
import 'package:flutter_sdd_boilerplate/home/domain/entity/app_status.dart';
import 'package:flutter_sdd_boilerplate/home/domain/usecases/get_app_status.dart';
import 'package:flutter_sdd_boilerplate/home/presentation/home/bloc/home_bloc.dart';
import 'package:flutter_sdd_boilerplate/home/presentation/home/bloc/home_event.dart';
import 'package:flutter_sdd_boilerplate/home/presentation/home/bloc/home_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetAppStatus extends Mock implements GetAppStatus {}

void main() {
  late _MockGetAppStatus getAppStatus;

  const AppStatus status = AppStatus(status: 'ok', version: '1.0.0');
  const Failure failure = NetworkFailure(message: 'offline');

  setUp(() => getAppStatus = _MockGetAppStatus());

  test('estado inicial é initial', () {
    expect(HomeBloc(getAppStatus).state, const HomeState());
  });

  blocTest<HomeBloc, HomeState>(
    'emite loading e success quando o use case devolve o estado',
    setUp: () =>
        when(() => getAppStatus())
            .thenAnswer((_) async => const Right<Failure, AppStatus>(status)),
    build: () => HomeBloc(getAppStatus),
    act: (HomeBloc bloc) => bloc.add(const HomeStatusRequested()),
    expect: () => const <HomeState>[
      HomeState(status: HomeStatus.loading),
      HomeState(status: HomeStatus.success, appStatus: status),
    ],
  );

  blocTest<HomeBloc, HomeState>(
    'emite loading e failure quando o use case falha',
    setUp: () =>
        when(() => getAppStatus())
            .thenAnswer((_) async => const Left<Failure, AppStatus>(failure)),
    build: () => HomeBloc(getAppStatus),
    act: (HomeBloc bloc) => bloc.add(const HomeStatusRequested()),
    expect: () => const <HomeState>[
      HomeState(status: HomeStatus.loading),
      HomeState(status: HomeStatus.failure, failure: failure),
    ],
  );
}
