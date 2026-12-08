import 'package:flutter_sdd_boilerplate/core/api/generated/clients/app_status_client.dart';
import 'package:flutter_sdd_boilerplate/core/api/generated/models/app_status_response_dto.dart';
import 'package:flutter_sdd_boilerplate/core/api/guard_api_call.dart';
import 'package:flutter_sdd_boilerplate/home/domain/entity/app_status.dart';

abstract class AppStatusRemoteDataSource {
  /// Lança `ApiException` ou `NetworkException`.
  Future<AppStatus> getAppStatus();
}

/// Usa o client gerado do contrato OpenAPI; a conversão DTO → entidade fica
/// aqui, para o domínio não depender dos models gerados.
class AppStatusRemoteDataSourceImpl implements AppStatusRemoteDataSource {
  const AppStatusRemoteDataSourceImpl(this._client);

  final AppStatusClient _client;

  @override
  Future<AppStatus> getAppStatus() async {
    final AppStatusResponseDto dto = await guardApiCall(
      _client.appStatusControllerGet,
    );
    return AppStatus(status: dto.status, version: dto.version);
  }
}
