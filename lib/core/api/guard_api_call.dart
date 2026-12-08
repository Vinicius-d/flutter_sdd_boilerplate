import 'package:dio/dio.dart';
import 'package:flutter_sdd_boilerplate/core/errors/exceptions.dart';
import 'package:retrofit/retrofit.dart';

/// Executa uma chamada do client gerado e devolve o corpo tipado, convertendo
/// falhas do Dio nas exceções do app. Todo data source chama o client por
/// aqui, para que os repositórios só conheçam [ApiException] e
/// [NetworkException].
Future<T> guardApiCall<T>(Future<HttpResponse<T>> Function() call) async {
  try {
    final HttpResponse<T> response = await call();
    return response.data;
  } on DioException catch (error) {
    final Response<dynamic>? response = error.response;
    if (response == null) {
      throw NetworkException(error.message ?? error.type.name);
    }
    throw ApiException(
      message: response.statusMessage ?? error.type.name,
      statusCode: response.statusCode ?? 0,
    );
  }
}
