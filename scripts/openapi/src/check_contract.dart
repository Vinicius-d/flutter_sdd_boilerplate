// Checker do contrato OpenAPI: somente leitura. O código gerado não é
// versionado (é recriado do snapshot pelo gate), então o checker confere só o
// snapshot.
import 'dart:io';

import 'package:path/path.dart' as p;

import 'contract.dart';
import 'normalize.dart';

class ContractReport {
  final List<String> errors = <String>[];
  final List<String> warnings = <String>[];
}

/// Confere se o snapshot existe e está exatamente como o sync o grava
/// (normalizado e no formato canônico): edição manual ou normalizador alterado
/// sem novo sync falham. Com [backendContract] existente, avisa (sem falhar)
/// se o contrato do backend mudou desde o último sync.
ContractReport checkContract(String root, {String? backendContract}) {
  final ContractReport report = ContractReport();
  final File snapshot = File(p.join(root, snapshotPath));
  if (!snapshot.existsSync()) {
    report.errors.add('Snapshot do contrato ausente ($snapshotPath).');
    return report;
  }

  final String current = normalizeLineEndings(snapshot.readAsStringSync());
  if (encodeJson(normalizeForApp(readJson(snapshot.path))) != current) {
    report.errors.add(
      '$snapshotPath não está normalizado como o sync o grava '
      '(edição manual ou normalizador alterado sem novo sync).',
    );
  }

  if (backendContract != null && File(backendContract).existsSync()) {
    if (snapshotFrom(backendContract) != current) {
      report.warnings.add(
        'O contrato do backend ($backendContract) mudou desde '
        'o último sync. Revise e rode: $syncCommand',
      );
    }
  }

  if (report.errors.isNotEmpty) {
    report.errors.add('Não edite o snapshot; atualize com: $syncCommand');
  }
  return report;
}
