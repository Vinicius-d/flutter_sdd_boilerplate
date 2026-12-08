// Prepara o projeto depois do `flutter pub get`:
// versão no .env, strings do slang e contrato OpenAPI. O código gerado não é
// versionado, então um checkout novo só compila depois deste comando.
//
//   dart run scripts/setup.dart
//
// O contrato é sincronizado do backend quando o openapi.json dele é
// encontrado (BACKEND_CONTRACT ou defaultBackendContract); senão o client é
// gerado a partir do snapshot versionado.
import 'dart:io';

import 'package:path/path.dart' as p;

import 'openapi/src/generate.dart';

Future<int> main(List<String> args) async {
  final String root = p.dirname(p.dirname(Platform.script.toFilePath()));
  try {
    await runTool(root, 'dart', <String>['run', 'scripts/pubspec_to_env.dart']);
    await runTool(root, 'dart', <String>['run', 'slang']);
    await runTool(root, 'dart', <String>[
      'run',
      'scripts/openapi/sync.dart',
      '--if-available',
    ]);
    stdout.writeln('Projeto pronto: .env, i18n e client OpenAPI gerados.');
    return exitCode = 0;
  } on ProcessException catch (error) {
    stderr.writeln('setup falhou: ${error.executable} ${error.message}');
    return exitCode = 1;
  }
}
