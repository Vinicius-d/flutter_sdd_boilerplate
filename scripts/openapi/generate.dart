// Gera client e models do contrato OpenAPI a partir do snapshot versionado
// (contracts/backend-openapi.json). Não precisa do backend; o gate (passo
// `codegen`) e o scripts/setup.dart usam este comando.
//
//   dart run scripts/openapi/generate.dart
import 'dart:io';

import 'package:path/path.dart' as p;

import 'src/generate.dart';

Future<int> main(List<String> args) async {
  final String root = p.dirname(
    p.dirname(p.dirname(Platform.script.toFilePath())),
  );
  try {
    await generateClient(root);
    stdout.writeln('Client OpenAPI gerado em lib/core/api/generated/.');
    return exitCode = 0;
  } on ProcessException catch (error) {
    stderr.writeln('Geração falhou: ${error.executable} ${error.message}');
    return exitCode = 1;
  } on FileSystemException catch (error) {
    stderr.writeln('${error.message}: ${error.path}');
    return exitCode = 1;
  }
}
