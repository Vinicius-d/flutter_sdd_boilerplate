// Lista os marcadores `TODO(bootstrap)` restantes (somente leitura). Também
// roda no passo `bootstrap` de scripts/quality/check.dart.
//
//   dart run scripts/bootstrap/check.dart
//
// Com BOOTSTRAP.md presente, os marcadores são avisos (adaptação em
// andamento). Sem ele, qualquer marcador reprova.
import 'dart:io';

import 'package:path/path.dart' as p;

import 'src/check_bootstrap.dart';

void main() {
  final String root = p.dirname(
    p.dirname(p.dirname(Platform.script.toFilePath())),
  );
  final BootstrapReport report = checkBootstrap(root);
  printBootstrapReport(report);
  if (!report.ok) exitCode = 1;
}
