import 'package:dartz/dartz.dart';
import 'package:flutter_sdd_boilerplate/core/errors/exceptions.dart';
import 'package:flutter_sdd_boilerplate/core/errors/failures.dart';
import 'package:flutter_sdd_boilerplate/home/data/data_source/app_status_remote_data_source.dart';
import 'package:flutter_sdd_boilerplate/home/data/repo/app_status_repo_impl.dart';
import 'package:flutter_sdd_boilerplate/home/domain/entity/app_status.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRemote extends Mock implements AppStatusRemoteDataSource {}

void main() {
  late _MockRemote remote;
  late AppStatusRepoImpl repo;

  setUp(() {
    remote = _MockRemote();
    repo = AppStatusRepoImpl(remote);
  });

  test('devolve Right com o estado do data source', () async {
    const AppStatus status = AppStatus(status: 'ok', version: '1.0.0');
    when(() => remote.getAppStatus()).thenAnswer((_) async => status);

    expect(await repo.getAppStatus(), const Right<Failure, AppStatus>(status));
  });

  test('converte ApiException em ApiFailure', () async {
    when(() => remote.getAppStatus()).thenThrow(
      const ApiException(message: 'Internal Server Error', statusCode: 500),
    );

    expect(
      await repo.getAppStatus(),
      const Left<Failure, AppStatus>(
        ApiFailure(message: 'Internal Server Error', statusCode: 500),
      ),
    );
  });

  test('converte NetworkException em NetworkFailure', () async {
    when(() => remote.getAppStatus())
        .thenThrow(const NetworkException('timeout'));

    expect(
      await repo.getAppStatus(),
      const Left<Failure, AppStatus>(NetworkFailure(message: 'timeout')),
    );
  });
}
