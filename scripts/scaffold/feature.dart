// Gera um módulo de feature no padrão do projeto (lib/home/ é a referência):
// domain/data/presentation, Bloc com eventos, i18n e testes, inclusive o de
// escala de fonte. Não altera os composition roots: imprime os trechos.
//
//   dart run scripts/scaffold/feature.dart <nome_em_snake_case>
import 'dart:io';

import 'package:path/path.dart' as p;

import '../openapi/src/generate.dart' show runTool;
import 'src/templates.dart';

String _packageName(String root) {
  final RegExpMatch? match = RegExp(
    r'^name:\s*(\S+)',
    multiLine: true,
  ).firstMatch(File(p.join(root, 'pubspec.yaml')).readAsStringSync());
  if (match == null) throw StateError('name ausente no pubspec.yaml');
  return match.group(1)!;
}

Future<int> main(List<String> args) async {
  if (args.length != 1 || !featureNamePattern.hasMatch(args.single)) {
    stderr.writeln(
      'Uso: dart run scripts/scaffold/feature.dart <nome_em_snake_case>',
    );
    return exitCode = 2;
  }
  final String feature = args.single;
  final String root = p.dirname(
    p.dirname(p.dirname(Platform.script.toFilePath())),
  );
  if (Directory(p.join(root, 'lib', feature)).existsSync()) {
    stderr.writeln('lib/$feature/ já existe; nada foi gerado.');
    return exitCode = 1;
  }

  final String package = _packageName(root);
  final Map<String, String> files = featureFiles(package, feature);
  for (final MapEntry<String, String> entry in files.entries) {
    final File file = File(p.join(root, entry.key));
    if (file.existsSync()) {
      stderr.writeln('${entry.key} já existe; nada foi gerado.');
      return exitCode = 1;
    }
  }
  for (final MapEntry<String, String> entry in files.entries) {
    File(p.join(root, entry.key))
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(entry.value);
    stdout.writeln('criado ${entry.key}');
  }

  try {
    await runTool(root, 'dart', <String>['run', 'slang']);
    await runTool(root, 'dart', <String>[
      'format',
      'lib/$feature',
      'test/$feature',
    ]);
  } on ProcessException catch (error) {
    stderr.writeln('Falha ao finalizar: ${error.executable} ${error.message}');
    return exitCode = 1;
  }
  stdout.writeln(nextSteps(package, feature));
  return exitCode = 0;
}
