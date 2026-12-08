// Gate de arquitetura (somente leitura). Também roda no passo `architecture`
// de scripts/quality/check.dart.
//
//   dart run scripts/architecture/check.dart
import 'dart:io';

import 'package:path/path.dart' as p;

import 'src/check_architecture.dart';
import 'src/rules.dart';

void main() {
  final String root = p.dirname(
    p.dirname(p.dirname(Platform.script.toFilePath())),
  );
  final List<ArchitectureViolation> violations = checkArchitecture(root);
  for (final ArchitectureViolation violation in violations) {
    stderr.writeln(violation);
  }
  if (violations.isNotEmpty) {
    exitCode = 1;
    return;
  }
  stdout.writeln('Arquitetura: camadas e composition roots válidos.');
}
