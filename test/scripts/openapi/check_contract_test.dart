import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../../../scripts/openapi/src/check_contract.dart';
import '../../../scripts/openapi/src/contract.dart';

const String _backendContract = '''
{
  "openapi": "3.0.0",
  "info": {"title": "API", "version": "2.0"},
  "paths": {
    "/api/mood/find-paged": {
      "get": {
        "operationId": "MoodController_findPaged",
        "security": [{"access-token": []}],
        "responses": {"200": {"description": ""}}
      }
    }
  },
  "components": {"schemas": {}, "securitySchemes": {"access-token": {}}}
}
''';

/// Repositório mínimo sincronizado: snapshot gravado pelo sync.
class _Fixture {
  _Fixture()
    : root = Directory.systemTemp.createTempSync('openapi_check_').path {
    write('backend/openapi.json', _backendContract);
    write(snapshotPath, snapshotFrom(path('backend/openapi.json')));
  }

  final String root;

  String path(String relative) => p.join(root, relative);

  void write(String relative, String content) => File(path(relative))
    ..parent.createSync(recursive: true)
    ..writeAsStringSync(content);

  ContractReport check() =>
      checkContract(root, backendContract: path('backend/openapi.json'));

  void dispose() => Directory(root).deleteSync(recursive: true);
}

void main() {
  late _Fixture fixture;

  setUp(() => fixture = _Fixture());
  tearDown(() => fixture.dispose());

  test('snapshot gravado pelo sync passa sem erros nem avisos', () {
    final ContractReport report = fixture.check();
    expect(report.errors, isEmpty);
    expect(report.warnings, isEmpty);
  });

  test('snapshot editado à mão com allOf falha indicando o sync', () {
    fixture.write(
      snapshotPath,
      File(fixture.path(snapshotPath)).readAsStringSync().replaceFirst(
        '"components": {',
        '"components": {\n    "x": {"allOf": []},',
      ),
    );
    final ContractReport report = fixture.check();
    expect(report.errors.first, contains('não está normalizado'));
    expect(report.errors.last, contains(syncCommand));
  });

  test('snapshot fora do formato canônico falha', () {
    fixture.write(
      snapshotPath,
      File(fixture.path(snapshotPath)).readAsStringSync().replaceAll('  ', ' '),
    );
    expect(fixture.check().errors.first, contains('não está normalizado'));
  });

  test('fim de linha CRLF não acusa divergência', () {
    fixture.write(
      snapshotPath,
      File(fixture.path(snapshotPath))
          .readAsStringSync()
          .replaceAll('\n', '\r\n'),
    );
    expect(fixture.check().errors, isEmpty);
  });

  test('contrato do backend alterado só gera aviso', () {
    fixture.write(
      'backend/openapi.json',
      _backendContract.replaceFirst('/api/mood/find-paged', '/api/mood/list'),
    );
    final ContractReport report = fixture.check();
    expect(report.errors, isEmpty);
    expect(report.warnings.single, contains(syncCommand));
  });

  test('snapshot ausente falha', () {
    File(fixture.path(snapshotPath)).deleteSync();
    expect(fixture.check().errors.single, contains('ausente'));
  });

  test('securedOperationsSource lista só as operações com access-token', () {
    expect(
      securedOperationsSource(readJson(fixture.path(snapshotPath))),
      contains(r"('GET', r'^/api/mood/find-paged$'),"),
    );
  });

  test('snapshot real do repositório está normalizado', () {
    expect(checkContract(Directory.current.path).errors, isEmpty);
  });
}
