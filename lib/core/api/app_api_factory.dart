import 'package:dio/dio.dart';
import 'package:flutter_sdd_boilerplate/core/api/auth_token_interceptor.dart';
import 'package:flutter_sdd_boilerplate/core/api/generated/app_api.dart';
import 'package:flutter_sdd_boilerplate/core/config/environment.dart';

const Duration _timeout = Duration(seconds: 30);

/// Client gerado do contrato OpenAPI. [httpClientAdapter] substitui o
/// transporte HTTP nos testes.
AppApi createAppApi({
  required Environment environment,
  required AccessTokenProvider tokens,
  HttpClientAdapter? httpClientAdapter,
}) {
  final Dio dio = Dio(
    BaseOptions(
      baseUrl: environment.apiBaseUrl,
      connectTimeout: _timeout,
      receiveTimeout: _timeout,
    ),
  );
  if (httpClientAdapter != null) dio.httpClientAdapter = httpClientAdapter;
  dio.interceptors.add(AuthTokenInterceptor(tokens));
  return AppApi(dio, baseUrl: environment.apiBaseUrl);
}
