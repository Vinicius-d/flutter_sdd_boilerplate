import 'package:dio/dio.dart';
import 'package:flutter_sdd_boilerplate/core/api/auth_token_interceptor.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_http_adapter.dart';

class _FixedToken implements AccessTokenProvider {
  @override
  Future<String?> accessToken() async => 'token-falso';
}

void main() {
  late FakeHttpAdapter adapter;
  late Dio dio;

  setUp(() {
    adapter = FakeHttpAdapter((_) => FakeHttpAdapter.json(<String, Object>{}));
    dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
      ..httpClientAdapter = adapter
      ..interceptors.add(
        AuthTokenInterceptor(
          _FixedToken(),
          secured: const <(String, String)>[('GET', r'^/api/me$')],
        ),
      );
  });

  test('envia o token nas operações autenticadas do contrato', () async {
    await dio.get<Object>('/api/me');
    expect(
      adapter.requests.single.headers['Authorization'],
      'Bearer token-falso',
    );
  });

  test('não envia o token em operações públicas', () async {
    await dio.get<Object>('/api/status');
    expect(
      adapter.requests.single.headers.containsKey('Authorization'),
      isFalse,
    );
  });
}
