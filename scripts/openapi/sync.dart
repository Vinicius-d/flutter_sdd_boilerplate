// Atualiza o snapshot do contrato (contracts/backend-openapi.json) a partir do
// OpenAPI do backend e regenera o client. É o único writer do snapshot.
//
//   dart run scripts/openapi/sync.dart [--from <openapi.json do backend>]
//   dart run scripts/openapi/sync.dart --if-available
//
// Sem --from, usa a variável BACKEND_CONTRACT ou, na falta dela,
// ../backend/contracts/openapi.json (defaultBackendContract). Exporte esse
// arquivo no backend antes. Com --if-available (usado pelo
// scripts/setup.dart), quando o backend não é encontrado só gera o client a
// partir do snapshot versionado.
import 'dart:io';

import 'package:path/path.dart' as p;

import 'src/contract.dart';
import 'src/generate.dart';

const String _usage =
    'Uso: dart run scripts/openapi/sync.dart [--from <openapi.json>] [--if-available]';

Future<int> main(List<String> args) async {
  final String root = p.dirname(
    p.dirname(p.dirname(Platform.script.toFilePath())),
  );
  final bool ifAvailable = args.contains('--if-available');
  final int fromIndex = args.indexOf('--from');
  final bool invalid =
      (fromIndex >= 0 && fromIndex + 1 >= args.length) ||
      args.any(
        (String arg) =>
            arg.startsWith('--') && arg != '--from' && arg != '--if-available',
      );
  if (invalid) {
    stderr.writeln(_usage);
    return exitCode = 2;
  }
  final String source = backendContractPath(
    root,
    fromIndex >= 0 ? args[fromIndex + 1] : null,
  );

  try {
    if (File(source).existsSync()) {
      final File snapshot = File(p.join(root, snapshotPath));
      final String previous = snapshot.existsSync()
          ? normalizeLineEndings(snapshot.readAsStringSync())
          : '';
      final String next = snapshotFrom(source);
      snapshot
        ..parent.createSync(recursive: true)
        ..writeAsStringSync(next);
      stdout.writeln(
        previous == next
            ? 'Snapshot do contrato sem mudanças ($source).'
            : 'Snapshot do contrato ATUALIZADO a partir de $source: revise o '
                  'diff de $snapshotPath antes de commitar.',
      );
    } else if (ifAvailable) {
      stdout.writeln(
        'Contrato do backend não encontrado ($source); gerando o '
        'client a partir do snapshot versionado.',
      );
    } else {
      stderr.writeln(
        'Contrato do backend não encontrado: $source\n'
        'Exporte-o no backend e informe o caminho '
        'com --from ou com a variável $backendContractEnv.',
      );
      return exitCode = 1;
    }

    await generateClient(root);
    stdout.writeln('Client OpenAPI gerado em $generatedDir/.');
    return exitCode = 0;
  } on ProcessException catch (error) {
    stderr.writeln('sync falhou: ${error.executable} ${error.message}');
    return exitCode = 1;
  } on FileSystemException catch (error) {
    stderr.writeln('${error.message}: ${error.path}');
    return exitCode = 1;
  }
}
