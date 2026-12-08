// Templates do gerador de feature, sem I/O (testados em
// test/scripts/scaffold/templates_test.dart). Seguem o módulo de referência
// lib/home/: Clean Architecture + Bloc com eventos + testes.

final RegExp featureNamePattern = RegExp(r'^[a-z][a-z0-9]*(_[a-z0-9]+)*$');

/// `user_profile` → `UserProfile`.
String pascalCase(String snake) => snake
    .split('_')
    .map((String part) => part[0].toUpperCase() + part.substring(1))
    .join();

/// `user_profile` → `userProfile`.
String camelCase(String snake) {
  final String pascal = pascalCase(snake);
  return pascal[0].toLowerCase() + pascal.substring(1);
}

/// Arquivos da feature [feature] (snake_case) no pacote [package], por caminho
/// relativo à raiz.
Map<String, String> featureFiles(String package, String feature) {
  final String pascal = pascalCase(feature);
  final String camel = camelCase(feature);
  String render(String template) => template
      .replaceAll('__pkg__', package)
      .replaceAll('__f__', feature)
      .replaceAll('__P__', pascal)
      .replaceAll('__c__', camel);

  final String lib = 'lib/$feature';
  final String test = 'test/$feature';
  return <String, String>{
    '$lib/domain/entity/$feature.dart': render(_entity),
    '$lib/domain/repo/${feature}_repo.dart': render(_repo),
    '$lib/domain/usecases/get_$feature.dart': render(_usecase),
    '$lib/data/data_source/${feature}_remote_data_source.dart': render(
      _dataSource,
    ),
    '$lib/data/repo/${feature}_repo_impl.dart': render(_repoImpl),
    '$lib/presentation/$feature/bloc/${feature}_event.dart': render(_event),
    '$lib/presentation/$feature/bloc/${feature}_state.dart': render(_state),
    '$lib/presentation/$feature/bloc/${feature}_bloc.dart': render(_bloc),
    '$lib/presentation/$feature/${feature}_page.dart': render(_page),
    'lib/i18n/${camel}_pt_BR.i18n.csv': render(_csv),
    '$test/data/repo/${feature}_repo_impl_test.dart': render(_repoTest),
    '$test/presentation/$feature/bloc/${feature}_bloc_test.dart': render(
      _blocTest,
    ),
    '$test/presentation/$feature/${feature}_page_text_scale_test.dart': render(
      _pageTest,
    ),
  };
}

/// Trechos para registrar a feature nos composition roots.
String nextSteps(String package, String feature) {
  final String pascal = pascalCase(feature);
  return '''
Próximos passos:

1. Implemente o data source com o client gerado (guardApiCall), como em
   lib/home/data/data_source/app_status_remote_data_source.dart.

2. Registre em lib/core/di/service_locator.dart:

     sl
       ..registerLazySingleton<${pascal}RemoteDataSource>(() => <sua implementação>)
       ..registerLazySingleton<${pascal}Repo>(() => ${pascal}RepoImpl(sl()))
       ..registerLazySingleton<Get$pascal>(() => Get$pascal(sl()));

3. Adicione a rota em lib/core/routes/app_routes.dart e app_router.dart:

     GoRoute(
       path: AppRoutes.$feature,
       name: AppRoutes.${feature}Name,
       builder: (BuildContext context, GoRouterState state) =>
           BlocProvider<${pascal}Bloc>(
         create: (_) => ${pascal}Bloc(sl())..add(const ${pascal}Requested()),
         child: const ${pascal}Page(),
       ),
     ),

4. Ajuste as traduções em lib/i18n/${camelCase(feature)}_pt_BR.i18n.csv e rode
   dart run slang.

5. Se a mudança exigir SDD (docs/development-strategies/README.md), crie a
   spec antes de implementar o comportamento.

6. Valide: flutter test test/$feature && dart run scripts/quality/check.dart all
''';
}

const String _entity = r'''
import 'package:equatable/equatable.dart';

class __P__ extends Equatable {
  const __P__({required this.id});

  final String id;

  @override
  List<Object?> get props => <Object?>[id];
}
''';

const String _repo = r'''
import 'package:__pkg__/core/utils/type_def.dart';
import 'package:__pkg__/__f__/domain/entity/__f__.dart';

abstract class __P__Repo {
  ResultFuture<__P__> get__P__();
}
''';

const String _usecase = r'''
import 'package:__pkg__/core/utils/type_def.dart';
import 'package:__pkg__/domain/usecases/usecases.dart';
import 'package:__pkg__/__f__/domain/entity/__f__.dart';
import 'package:__pkg__/__f__/domain/repo/__f___repo.dart';

class Get__P__ extends UsecaseWithoutParams<__P__> {
  const Get__P__(this._repo);

  final __P__Repo _repo;

  @override
  ResultFuture<__P__> call() => _repo.get__P__();
}
''';

const String _dataSource = r'''
import 'package:__pkg__/__f__/domain/entity/__f__.dart';

/// Implemente com o client gerado do contrato OpenAPI, chamado dentro de
/// `guardApiCall`, convertendo o DTO na entidade aqui.
abstract class __P__RemoteDataSource {
  /// Lança `ApiException` ou `NetworkException`.
  Future<__P__> get__P__();
}
''';

const String _repoImpl = r'''
import 'package:dartz/dartz.dart';
import 'package:__pkg__/core/errors/exceptions.dart';
import 'package:__pkg__/core/errors/failures.dart';
import 'package:__pkg__/core/utils/type_def.dart';
import 'package:__pkg__/__f__/data/data_source/__f___remote_data_source.dart';
import 'package:__pkg__/__f__/domain/entity/__f__.dart';
import 'package:__pkg__/__f__/domain/repo/__f___repo.dart';

class __P__RepoImpl implements __P__Repo {
  const __P__RepoImpl(this._remote);

  final __P__RemoteDataSource _remote;

  @override
  ResultFuture<__P__> get__P__() async {
    try {
      return Right<Failure, __P__>(await _remote.get__P__());
    } on ApiException catch (error) {
      return Left<Failure, __P__>(ApiFailure.fromException(error));
    } on NetworkException catch (error) {
      return Left<Failure, __P__>(NetworkFailure.fromException(error));
    }
  }
}
''';

const String _event = r'''
import 'package:equatable/equatable.dart';

sealed class __P__Event extends Equatable {
  const __P__Event();

  @override
  List<Object?> get props => <Object?>[];
}

class __P__Requested extends __P__Event {
  const __P__Requested();
}
''';

const String _state = r'''
import 'package:equatable/equatable.dart';
import 'package:__pkg__/core/errors/failures.dart';
import 'package:__pkg__/__f__/domain/entity/__f__.dart';

enum __P__Status { initial, loading, success, failure }

class __P__State extends Equatable {
  const __P__State({
    this.status = __P__Status.initial,
    this.data,
    this.failure,
  });

  final __P__Status status;
  final __P__? data;
  final Failure? failure;

  __P__State copyWith({
    __P__Status? status,
    __P__? data,
    Failure? failure,
  }) {
    return __P__State(
      status: status ?? this.status,
      data: data ?? this.data,
      failure: failure,
    );
  }

  @override
  List<Object?> get props => <Object?>[status, data, failure];
}
''';

const String _bloc = r'''
import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:__pkg__/core/errors/failures.dart';
import 'package:__pkg__/__f__/domain/entity/__f__.dart';
import 'package:__pkg__/__f__/domain/usecases/get___f__.dart';
import 'package:__pkg__/__f__/presentation/__f__/bloc/__f___event.dart';
import 'package:__pkg__/__f__/presentation/__f__/bloc/__f___state.dart';

class __P__Bloc extends Bloc<__P__Event, __P__State> {
  __P__Bloc(this._get__P__) : super(const __P__State()) {
    on<__P__Requested>(_onRequested);
  }

  final Get__P__ _get__P__;

  Future<void> _onRequested(
    __P__Requested event,
    Emitter<__P__State> emit,
  ) async {
    emit(state.copyWith(status: __P__Status.loading));
    final Either<Failure, __P__> result = await _get__P__();
    result.fold(
      (Failure failure) => emit(
        state.copyWith(status: __P__Status.failure, failure: failure),
      ),
      (__P__ data) => emit(
        state.copyWith(status: __P__Status.success, data: data),
      ),
    );
  }
}
''';

const String _page = r'''
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:__pkg__/core/commons/failure_message.dart';
import 'package:__pkg__/core/commons/widgets/error_view.dart';
import 'package:__pkg__/generated/strings.g.dart';
import 'package:__pkg__/__f__/presentation/__f__/bloc/__f___bloc.dart';
import 'package:__pkg__/__f__/presentation/__f__/bloc/__f___event.dart';
import 'package:__pkg__/__f__/presentation/__f__/bloc/__f___state.dart';
import 'package:material_ui/material_ui.dart';

class __P__Page extends StatelessWidget {
  const __P__Page({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.t.__c__.title)),
      body: BlocBuilder<__P__Bloc, __P__State>(
        builder: (BuildContext context, __P__State state) {
          return switch (state.status) {
            __P__Status.initial ||
            __P__Status.loading =>
              const Center(child: CircularProgressIndicator()),
            __P__Status.failure => ErrorView(
                message: state.failure!.localized(context.t),
                onRetry: () =>
                    context.read<__P__Bloc>().add(const __P__Requested()),
              ),
            __P__Status.success => ListView(
                padding: const EdgeInsets.all(16),
                children: <Widget>[Text(state.data!.id)],
              ),
          };
        },
      ),
    );
  }
}
''';

const String _csv = r'''
key,pt-BR,en-US,es-ES
title,__P__,__P__,__P__
''';

const String _repoTest = r'''
import 'package:dartz/dartz.dart';
import 'package:__pkg__/core/errors/exceptions.dart';
import 'package:__pkg__/core/errors/failures.dart';
import 'package:__pkg__/__f__/data/data_source/__f___remote_data_source.dart';
import 'package:__pkg__/__f__/data/repo/__f___repo_impl.dart';
import 'package:__pkg__/__f__/domain/entity/__f__.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRemote extends Mock implements __P__RemoteDataSource {}

void main() {
  late _MockRemote remote;
  late __P__RepoImpl repo;

  setUp(() {
    remote = _MockRemote();
    repo = __P__RepoImpl(remote);
  });

  test('devolve Right com o dado do data source', () async {
    const __P__ data = __P__(id: '1');
    when(() => remote.get__P__()).thenAnswer((_) async => data);

    expect(await repo.get__P__(), const Right<Failure, __P__>(data));
  });

  test('converte ApiException em ApiFailure', () async {
    when(() => remote.get__P__())
        .thenThrow(const ApiException(message: 'erro', statusCode: 500));

    expect(
      await repo.get__P__(),
      const Left<Failure, __P__>(ApiFailure(message: 'erro', statusCode: 500)),
    );
  });

  test('converte NetworkException em NetworkFailure', () async {
    when(() => remote.get__P__()).thenThrow(const NetworkException('offline'));

    expect(
      await repo.get__P__(),
      const Left<Failure, __P__>(NetworkFailure(message: 'offline')),
    );
  });
}
''';

const String _blocTest = r'''
import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:__pkg__/core/errors/failures.dart';
import 'package:__pkg__/__f__/domain/entity/__f__.dart';
import 'package:__pkg__/__f__/domain/usecases/get___f__.dart';
import 'package:__pkg__/__f__/presentation/__f__/bloc/__f___bloc.dart';
import 'package:__pkg__/__f__/presentation/__f__/bloc/__f___event.dart';
import 'package:__pkg__/__f__/presentation/__f__/bloc/__f___state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockGet__P__ extends Mock implements Get__P__ {}

void main() {
  late _MockGet__P__ get__P__;

  const __P__ data = __P__(id: '1');
  const Failure failure = NetworkFailure(message: 'offline');

  setUp(() => get__P__ = _MockGet__P__());

  blocTest<__P__Bloc, __P__State>(
    'emite loading e success',
    setUp: () => when(() => get__P__())
        .thenAnswer((_) async => const Right<Failure, __P__>(data)),
    build: () => __P__Bloc(get__P__),
    act: (__P__Bloc bloc) => bloc.add(const __P__Requested()),
    expect: () => const <__P__State>[
      __P__State(status: __P__Status.loading),
      __P__State(status: __P__Status.success, data: data),
    ],
  );

  blocTest<__P__Bloc, __P__State>(
    'emite loading e failure',
    setUp: () => when(() => get__P__())
        .thenAnswer((_) async => const Left<Failure, __P__>(failure)),
    build: () => __P__Bloc(get__P__),
    act: (__P__Bloc bloc) => bloc.add(const __P__Requested()),
    expect: () => const <__P__State>[
      __P__State(status: __P__Status.loading),
      __P__State(status: __P__Status.failure, failure: failure),
    ],
  );
}
''';

const String _pageTest = r'''
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:__pkg__/__f__/domain/entity/__f__.dart';
import 'package:__pkg__/__f__/presentation/__f__/__f___page.dart';
import 'package:__pkg__/__f__/presentation/__f__/bloc/__f___bloc.dart';
import 'package:__pkg__/__f__/presentation/__f__/bloc/__f___event.dart';
import 'package:__pkg__/__f__/presentation/__f__/bloc/__f___state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/pump_app.dart';
import '../../../helpers/text_scale_test_helper.dart';

class _MockBloc extends MockBloc<__P__Event, __P__State> implements __P__Bloc {}

void main() {
  testWidgetsAtTextScales('__P__Page não estoura',
      (WidgetTester tester, double scale) async {
    final _MockBloc bloc = _MockBloc();
    when(() => bloc.state).thenReturn(
      const __P__State(status: __P__Status.success, data: __P__(id: '1')),
    );

    await tester.pumpApp(
      BlocProvider<__P__Bloc>.value(value: bloc, child: const __P__Page()),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
''';
