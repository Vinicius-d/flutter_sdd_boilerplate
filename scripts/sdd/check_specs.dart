// Checker estrutural do SDD (somente leitura).
//
//   dart run scripts/sdd/check_specs.dart [--root <raiz>] [--file <documento> ...]
//
// Código de saída: 0 sem violações, 1 com violações ou erro de execução,
// 2 para uso inválido.
import 'dart:io';

import 'package:path/path.dart' as p;

import 'src/catalog.dart';
import 'src/diagnostic.dart';

void main(List<String> args) {
  String root = p.dirname(p.dirname(p.dirname(Platform.script.toFilePath())));
  final List<String> extraFiles = <String>[];
  for (int index = 0; index < args.length; index += 2) {
    final bool hasValue = index + 1 < args.length;
    if (!hasValue || !<String>['--root', '--file'].contains(args[index])) {
      stderr.writeln(
        'Uso: dart run scripts/sdd/check_specs.dart [--root <raiz>] [--file <documento> ...]',
      );
      exitCode = 2;
      return;
    }
    if (args[index] == '--root') {
      root = p.absolute(args[index + 1]);
    } else {
      extraFiles.add(args[index + 1]);
    }
  }
  try {
    final List<SddDiagnostic> diagnostics = checkCatalog(
      root,
      extraFiles: extraFiles,
    );
    for (final SddDiagnostic diagnostic in diagnostics) {
      stderr.writeln(diagnostic);
    }
    if (diagnostics.isNotEmpty) {
      exitCode = 1;
      return;
    }
    stdout.writeln(
      'SDD: catálogo, estados, gates, cobertura e links válidos (verificação estrutural somente leitura).',
    );
  } on FileSystemException catch (error) {
    stderr.writeln('SDD [execution]: ${error.message} (${error.path})');
    exitCode = 1;
  }
}
