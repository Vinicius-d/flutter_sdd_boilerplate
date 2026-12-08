// Geração do client a partir do snapshot versionado. Não precisa do backend.
import 'dart:io';

import 'package:path/path.dart' as p;

import 'contract.dart';

/// Executa um comando na raiz do repositório, herdando o terminal.
Future<void> runTool(String root, String executable, List<String> args) async {
  stdout.writeln('> $executable ${args.join(' ')}');
  final Process process = await Process.start(
    executable,
    args,
    workingDirectory: root,
    mode: ProcessStartMode.inheritStdio,
    // `dart`/`flutter` são .bat no Windows e só iniciam via shell.
    runInShell: Platform.isWindows,
  );
  final int code = await process.exitCode;
  if (code != 0) {
    throw ProcessException(executable, args, 'saiu com código $code', code);
  }
}

/// Recria `lib/core/api/generated/` do zero a partir do snapshot:
/// `swagger_parser`, mapa de operações autenticadas e `build_runner`.
Future<void> generateClient(String root) async {
  final File snapshot = File(p.join(root, snapshotPath));
  if (!snapshot.existsSync()) {
    throw FileSystemException(
      'Snapshot do contrato ausente; rode $syncCommand',
      snapshot.path,
    );
  }
  final Directory generated = Directory(p.join(root, generatedDir));
  if (generated.existsSync()) generated.deleteSync(recursive: true);

  await runTool(root, 'dart', <String>['run', 'swagger_parser']);
  File(p.join(root, generatedDir, securedFile))
      .writeAsStringSync(securedOperationsSource(readJson(snapshot.path)));
  await runTool(root, 'dart', <String>['run', 'build_runner', 'build']);
}
