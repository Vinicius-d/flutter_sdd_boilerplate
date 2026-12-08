// Caminhos e artefatos derivados do contrato OpenAPI, compartilhados pelo
// sync, pela geração e pelo checker.
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'normalize.dart';

/// Contrato do backend normalizado para o app: único artefato versionado.
const String snapshotPath = 'contracts/backend-openapi.json';
const String configPath = 'swagger_parser.yaml';

/// Client e models gerados a partir do snapshot; não versionados.
const String generatedDir = 'lib/core/api/generated';
const String securedFile = 'secured_operations.dart';

/// Contrato exportado pelo backend quando o repositório fica ao lado do app.
/// TODO(bootstrap): aponte para o repositório do backend do app.
const String defaultBackendContract = '../backend/contracts/openapi.json';

/// Variável de ambiente com o caminho do `openapi.json` do backend, para
/// máquinas em que o repositório do backend não fica ao lado do app.
const String backendContractEnv = 'BACKEND_CONTRACT';

const String syncCommand = 'dart run scripts/openapi/sync.dart';
const String generateCommand = 'dart run scripts/openapi/generate.dart';

/// Caminho do contrato do backend: `--from`, depois a variável de ambiente,
/// depois o repositório vizinho.
String backendContractPath(String root, String? from) => p.normalize(
  p.join(
    root,
    from ?? Platform.environment[backendContractEnv] ?? defaultBackendContract,
  ),
);

/// Fins de linha normalizados (LF), para comparações não dependerem do
/// `core.autocrlf` de cada máquina.
String normalizeLineEndings(String text) => text.replaceAll('\r\n', '\n');

String encodeJson(Object? value) =>
    '${const JsonEncoder.withIndent('  ').convert(value)}\n';

Map<String, dynamic> readJson(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

/// Contrato do backend normalizado para o app, pronto para gravar.
String snapshotFrom(String backendContractPath) =>
    encodeJson(normalizeForApp(readJson(backendContractPath)));

/// Fonte Dart do mapa de operações autenticadas, usado pela ponte com o
/// `ApiClient` para decidir quando enviar o token.
String securedOperationsSource(Map<String, dynamic> snapshot) {
  final StringBuffer buffer = StringBuffer()
    ..writeln('// GENERATED CODE - DO NOT MODIFY BY HAND')
    ..writeln('// Gerado por $generateCommand a partir de $snapshotPath.')
    ..writeln()
    ..writeln('/// Operações que exigem o token da usuária (`access-token`):')
    ..writeln('/// método HTTP e expressão do caminho já resolvido.')
    ..writeln(
      'const List<(String, String)> securedOperations = <(String, String)>[',
    );
  for (final SecuredOperation operation in securedOperations(snapshot)) {
    buffer.writeln("  ('${operation.method}', r'${operation.pattern}'),");
  }
  buffer.writeln('];');
  return buffer.toString();
}
