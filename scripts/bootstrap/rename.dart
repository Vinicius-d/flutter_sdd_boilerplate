// Renomeia o boilerplate: pacote Dart, imports, applicationId/namespace do
// Android, pacote do MainActivity, bundle id e nomes do iOS e nome exibido
// dos flavors. Rode uma vez, logo após copiar o boilerplate.
//
//   dart run scripts/bootstrap/rename.dart --name meu_app --org com.acme \
//     --display "Meu App"
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'src/rename.dart';

const String _usage = '''
Uso: dart run scripts/bootstrap/rename.dart --name <pacote> --org <org> [--display <nome>]

  --name     nome do pacote Dart (snake_case), ex.: meu_app
  --org      domínio reverso, ex.: com.acme (applicationId = <org>.<name>)
  --display  nome exibido no aparelho (padrão: --name)''';

const List<String> _textExtensions = <String>[
  '.dart',
  '.yaml',
  '.md',
  '.kts',
  '.kt',
  '.xml',
  '.pbxproj',
  '.plist',
  '.json',
  '.xcscheme',
];

String? _option(List<String> args, String name) {
  final int index = args.indexOf(name);
  return index >= 0 && index + 1 < args.length ? args[index + 1] : null;
}

List<String> _files(String root) {
  final ProcessResult result = Process.runSync(
    'git',
    <String>['ls-files', '--cached', '--others', '--exclude-standard'],
    workingDirectory: root,
    stdoutEncoding: utf8,
  );
  if (result.exitCode != 0) {
    throw StateError('git ls-files falhou: ${result.stderr}');
  }
  return (result.stdout as String)
      .split(RegExp(r'\r?\n'))
      .where(
        (String file) =>
            file.isNotEmpty &&
            !file.startsWith('scripts/bootstrap/') &&
            !file.startsWith('test/scripts/bootstrap/') &&
            _textExtensions.any(file.endsWith),
      )
      .toList();
}

void _moveMainActivity(String root, RenamePlan plan) {
  final String kotlin = p.join(root, 'android/app/src/main/kotlin');
  final Directory from = Directory(
    p.joinAll(<String>[kotlin, ...plan.oldAndroidId.split('.')]),
  );
  final Directory to = Directory(
    p.joinAll(<String>[kotlin, ...plan.newAndroidId.split('.')]),
  );
  if (!from.existsSync() || from.path == to.path) return;
  to.createSync(recursive: true);
  for (final FileSystemEntity entity in from.listSync()) {
    entity.renameSync(p.join(to.path, p.basename(entity.path)));
  }
  // Remove os diretórios antigos que ficaram vazios.
  Directory current = from;
  while (current.path != kotlin && current.listSync().isEmpty) {
    current.deleteSync();
    current = current.parent;
  }
}

void main(List<String> args) {
  final String? name = _option(args, '--name');
  final String? org = _option(args, '--org');
  if (name == null ||
      org == null ||
      !packageNamePattern.hasMatch(name) ||
      !orgPattern.hasMatch(org)) {
    stderr.writeln(_usage);
    exitCode = 2;
    return;
  }
  final String root = p.dirname(
    p.dirname(p.dirname(Platform.script.toFilePath())),
  );
  final String pubspec = File(p.join(root, 'pubspec.yaml')).readAsStringSync();
  final String oldName = RegExp(
    r'^name:\s*(\S+)',
    multiLine: true,
  ).firstMatch(pubspec)!.group(1)!;
  final String gradle = File(p.join(root, 'android/app/build.gradle.kts'))
      .readAsStringSync();
  final String oldAndroidId = RegExp(r'applicationId = "([^"]+)"')
      .firstMatch(gradle)!
      .group(1)!;
  if (!oldAndroidId.endsWith('.$oldName')) {
    stderr.writeln(
      'applicationId ($oldAndroidId) não termina em .$oldName; '
      'o rename já foi feito ou o projeto foi alterado à mão.',
    );
    exitCode = 1;
    return;
  }

  final RenamePlan plan = RenamePlan(
    oldName: oldName,
    newName: name,
    oldOrg: oldAndroidId.substring(0, oldAndroidId.length - oldName.length - 1),
    newOrg: org,
    displayName: _option(args, '--display') ?? name,
  );

  int changed = 0;
  for (final String file in _files(root)) {
    final File source = File(p.join(root, file));
    if (!source.existsSync()) continue;
    final String before = source.readAsStringSync();
    final String after = renameContent(file, before, plan);
    if (after != before) {
      source.writeAsStringSync(after);
      changed++;
    }
  }
  _moveMainActivity(root, plan);

  stdout.writeln('''
Rename concluído: ${plan.oldName} → ${plan.newName} ($changed arquivo(s)).
  Android: ${plan.newAndroidId}
  iOS:     ${plan.newIosId}

Em seguida:
  flutter pub get && dart run scripts/setup.dart
  dart run scripts/quality/check.dart all
  Revise BOOTSTRAP.md para os itens restantes.''');
}
