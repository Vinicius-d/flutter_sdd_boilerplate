// Checker do contrato OpenAPI (somente leitura). Também roda no passo
// `contract` de scripts/quality/check.dart.
//
//   dart run scripts/openapi/check.dart [--from <openapi.json do backend>]
//
// Código de saída 1 quando o snapshot não está como o sync o grava. Mudança no
// contrato do backend só gera aviso.
import 'dart:io';

import 'package:path/path.dart' as p;

import 'src/check_contract.dart';
import 'src/contract.dart';

void main(List<String> args) {
  final String root = p.dirname(
    p.dirname(p.dirname(Platform.script.toFilePath())),
  );
  final int fromIndex = args.indexOf('--from');
  final ContractReport report = checkContract(
    root,
    backendContract: backendContractPath(
      root,
      fromIndex >= 0 && fromIndex + 1 < args.length
          ? args[fromIndex + 1]
          : null,
    ),
  );
  for (final String warning in report.warnings) {
    stdout.writeln('AVISO: $warning');
  }
  for (final String error in report.errors) {
    stderr.writeln(error);
  }
  if (report.errors.isNotEmpty) {
    exitCode = 1;
    return;
  }
  stdout.writeln('Contrato OpenAPI: snapshot normalizado.');
}
