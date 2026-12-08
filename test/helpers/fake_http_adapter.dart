import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Transporte HTTP falso para testar o client gerado de ponta a ponta (Dio,
/// interceptors, serialização) sem rede.
class FakeHttpAdapter implements HttpClientAdapter {
  FakeHttpAdapter(this._handler);

  final ResponseBody Function(RequestOptions options) _handler;

  final List<RequestOptions> requests = <RequestOptions>[];

  static ResponseBody json(Object body, {int statusCode = 200}) =>
      ResponseBody.fromString(
        jsonEncode(body),
        statusCode,
        headers: <String, List<String>>{
          Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        },
      );

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return _handler(options);
  }

  @override
  void close({bool force = false}) {}
}
