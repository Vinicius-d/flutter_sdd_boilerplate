# Contrato da API do backend (OpenAPI)

Contrato entre o app e o backend REST. O snapshot que acompanha o boilerplate
(`GET /api/status`) é só um exemplo, usado pela feature `home`.

<!-- TODO(bootstrap): nomeie o repositório do backend e substitua o snapshot de
exemplo pelo contrato real (dart run scripts/openapi/sync.dart --from ...). -->

## Fonte e fluxo

O contrato nasce no backend, que o exporta como `openapi.json`. O app versiona
**somente** uma cópia normalizada, `contracts/backend-openapi.json`: o diff dela
é a mudança de contrato a revisar. O client e os models são derivados dela e não
são versionados.

| Artefato                         | Versionado | Quem escreve                                         |
| -------------------------------- | ---------- | ---------------------------------------------------- |
| `contracts/backend-openapi.json` | Sim        | somente `scripts/openapi/sync.dart`                  |
| `swagger_parser.yaml`            | Sim        | à mão (configuração do gerador)                      |
| `lib/core/api/generated/`        | Não        | `scripts/openapi/generate.dart` (setup e gate)       |

O sync normaliza o contrato antes de gerar (`scripts/openapi/src/normalize.dart`):

- remove as operações com esquemas de segurança de `excludedSecuritySchemes`
  (rotas que o app nunca chama, como servidor a servidor) e os schemas que só
  elas usam;
- achata `allOf` em schemas nomeados pelo `operationId`, porque o Dart não tem
  tipo de interseção e o payload se perderia;
- troca enums de string por `String`, com os valores permitidos na descrição do
  campo: um valor novo do backend chega cru ao app já instalado, em vez de virar
  `$unknown`. O app converte para os próprios enums, com fallback;
- troca `format: date` por `String`, para o dia civil não ser deslocado pelo
  fuso.

## Preparar o projeto

Um checkout novo só compila depois de gerar o client. Depois do
`flutter pub get`, rode:

```bash
dart run scripts/setup.dart   # .env (versão) + slang + contrato OpenAPI
```

O `setup` sincroniza o snapshot quando encontra o `openapi.json` do backend
(variável `BACKEND_CONTRACT` ou `defaultBackendContract` em
`scripts/openapi/src/contract.dart`); sem o backend, só gera o client a partir
do snapshot versionado.

## Quando o contrato mudar

```bash
dart run scripts/openapi/sync.dart --from <caminho>/openapi.json
```

Se o snapshot mudar, o sync avisa. Revise o diff de
`contracts/backend-openapi.json` antes de commitar: campo removido, tipo
alterado ou operação nova aparecem ali antes de chegar ao usuário. Mudança que
quebre um data source aparece no `flutter analyze` e nos testes. Mudança de
contrato exige SDD (ver o [roteador](../../development-strategies/README.md)):
o app publicado convive com o backend antigo e o novo.

## Gates

- **`contract`** (gate `static`): confere, sem escrever, se o snapshot está
  exatamente como o sync o grava. Edição manual falha com o comando de correção.
  Se o contrato do backend local divergir do snapshot, só avisa.
- **`codegen`**: recria `lib/core/api/generated/` do snapshot
  (`swagger_parser` + `build_runner`) antes da análise, dos testes e do build.
  Por isso o CI não precisa do backend.
- O diretório gerado fica fora do `flutter analyze` e do `dart format`: é
  recriado a cada execução, e uma correção à mão seria apagada.

As versões dos geradores são fixas no `pubspec.yaml`, para que toda máquina gere
o mesmo código.

## Usar o client gerado

Todo data source de endpoint REST usa o client gerado. A referência é
`lib/home/data/data_source/app_status_remote_data_source.dart`:

```dart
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
```

- O `AppApi` é registrado no `service_locator.dart`; o data source recebe o
  client do domínio por construtor (`sl<AppApi>().appStatus`).
- Toda chamada passa por `guardApiCall`, que converte falhas do Dio em
  `ApiException` (resposta com erro) ou `NetworkException` (sem resposta).
- A conversão DTO → entidade fica no data source. Entidades de domínio não
  dependem dos models gerados.

## Autenticação

O `AuthTokenInterceptor` envia `Authorization: Bearer <token>` somente nas
operações que o contrato marca com o esquema `accessTokenScheme` (mapa gerado
em `lib/core/api/generated/secured_operations.dart`). O token vem de um
`AccessTokenProvider`; o boilerplate registra o `NoAccessTokenProvider` até o
app ter sessão. Refresh de token e logout em 401 entram com a spec de
autenticação do app.
