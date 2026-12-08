import 'package:dartz/dartz.dart';
import 'package:flutter_sdd_boilerplate/core/errors/failures.dart';
import 'package:flutter_sdd_boilerplate/home/domain/entity/app_status.dart';
import 'package:flutter_sdd_boilerplate/home/domain/repo/app_status_repo.dart';
import 'package:flutter_sdd_boilerplate/home/domain/usecases/get_app_status.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAppStatusRepo extends Mock implements AppStatusRepo {}

void main() {
  late _MockAppStatusRepo repo;
  late GetAppStatus usecase;

  setUp(() {
    repo = _MockAppStatusRepo();
    usecase = GetAppStatus(repo);
  });

  test('devolve o estado do repositório', () async {
    const AppStatus status = AppStatus(status: 'ok', version: '1.0.0');
    when(() => repo.getAppStatus())
        .thenAnswer((_) async => const Right<Failure, AppStatus>(status));

    expect(await usecase(), const Right<Failure, AppStatus>(status));
    verify(() => repo.getAppStatus()).called(1);
  });
}
