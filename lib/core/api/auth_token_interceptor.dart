import 'package:dio/dio.dart';
import 'package:flutter_sdd_boilerplate/core/api/generated/secured_operations.dart';

/// Fonte do token de acesso. Sem autenticação no app, use
/// [NoAccessTokenProvider]; com sessão, implemente sobre o Secure Storage.
abstract class AccessTokenProvider {
  Future<String?> accessToken();
}

class NoAccessTokenProvider implements AccessTokenProvider {
  const NoAccessTokenProvider();

  @override
  Future<String?> accessToken() async => null;
}

/// Envia o token somente nas operações que o contrato OpenAPI marca como
/// autenticadas (`secured_operations.dart`, gerado do snapshot).
class AuthTokenInterceptor extends Interceptor {
  AuthTokenInterceptor(
    this._tokens, {
    List<(String, String)> secured = securedOperations,
  }) : _secured = <(String, RegExp)>[
         for (final (String method, String pattern) in secured)
           (method, RegExp(pattern)),
       ];

  final AccessTokenProvider _tokens;
  final List<(String, RegExp)> _secured;

  bool _isSecured(RequestOptions options) {
    final String method = options.method.toUpperCase();
    return _secured.any(
      ((String, RegExp) operation) =>
          operation.$1 == method && operation.$2.hasMatch(options.path),
    );
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (_isSecured(options)) {
      final String? token = await _tokens.accessToken();
      if (token != null) options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }
}
