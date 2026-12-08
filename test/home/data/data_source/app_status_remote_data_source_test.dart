import 'package:dio/dio.dart';
import 'package:flutter_sdd_boilerplate/core/api/app_api_factory.dart';
import 'package:flutter_sdd_boilerplate/core/api/auth_token_interceptor.dart';
import 'package:flutter_sdd_boilerplate/core/config/environment.dart';
import 'package:flutter_sdd_boilerplate/core/errors/exceptions.dart';
import 'package:flutter_sdd_boilerplate/home/data/data_source/app_status_remote_data_source.dart';
import 'package:flutter_sdd_boilerplate/home/domain/entity/app_status.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_http_adapter.dart';

AppStatusRemoteDataSource _dataSource(FakeHttpAdapter adapter) {
  return AppStatusRemoteDataSourceImpl(
    createAppApi(
      environment: const Environment(
        flavor: Flavor.dev,
        apiBaseUrl: 'https://api.test',
      ),
      tokens: const NoAccessTokenProvider(),
      httpClientAdapter: adapter,
    ).appStatus,
  );
}

void main() {
  test('chama GET /api/status e converte o DTO na entidade', () async {
    final FakeHttpAdapter adapter = FakeHttpAdapter(
      (_) => FakeHttpAdapter.json(<String, Object>{
        'status': 'ok',
        'version': '1.2.3',
      }),
    );

    final AppStatus status = await _dataSource(adapter).getAppStatus();

    expect(status, const AppStatus(status: 'ok', version: '1.2.3'));
    expect(adapter.requests.single.method, 'GET');
    expect(
      adapter.requests.single.uri.toString(),
      'https://api.test/api/status',
    );
  });

  test('status de erro vira ApiException', () {
    final FakeHttpAdapter adapter = FakeHttpAdapter(
      (_) => FakeHttpAdapter.json(<String, Object>{}, statusCode: 503),
    );

    expect(
      _dataSource(adapter).getAppStatus(),
      throwsA(
        isA<ApiException>().having(
          (ApiException e) => e.statusCode,
          'statusCode',
          503,
        ),
      ),
    );
  });

  test('falha de transporte vira NetworkException', () {
    final FakeHttpAdapter adapter = FakeHttpAdapter(
      (RequestOptions options) => throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline',
      ),
    );

    expect(
      _dataSource(adapter).getAppStatus(),
      throwsA(isA<NetworkException>()),
    );
  });
}
