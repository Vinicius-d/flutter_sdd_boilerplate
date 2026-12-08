import 'package:flutter_test/flutter_test.dart';

import '../../../scripts/quality/src/changes.dart';

void main() {
  group('dartFilesToFormat', () {
    test('mantém somente .dart fora de código gerado e diretórios locais', () {
      expect(
        dartFilesToFormat(<String>[
          'lib/home/home_page.dart',
          'lib/generated/strings.g.dart',
          '.claude/worktrees/x/lib/a.dart',
          'test/home/home_page_test.dart',
          'README.md',
          'lib/home/home_page.dart',
        ]),
        <String>['lib/home/home_page.dart', 'test/home/home_page_test.dart'],
      );
    });
  });

  group('markdownFilesToCheck', () {
    test('exclui templates SDD e mantém os demais documentos', () {
      expect(
        markdownFilesToCheck(<String>[
          'docs/development-strategies/sdd/templates/spec.md',
          'docs/development-strategies/sdd/plan.md',
          'AGENTS.md',
          'lib/main_dev.dart',
        ]),
        <String>['AGENTS.md', 'docs/development-strategies/sdd/plan.md'],
      );
    });
  });

  group('parsePushLines', () {
    const String zero = '0000000000000000000000000000000000000000';

    test('lê as quatro colunas e identifica branch nova e remoção', () {
      final List<PushUpdate> updates = parsePushLines(
        'refs/heads/a 1111 refs/heads/a 2222\n'
        'refs/heads/b 3333 refs/heads/b $zero\r\n'
        '(delete) $zero refs/heads/c 4444\n'
        'linha inválida\n',
      );
      expect(updates, hasLength(3));
      expect(updates[0].isNewBranch || updates[0].isDeletion, isFalse);
      expect(updates[1].isNewBranch, isTrue);
      expect(updates[2].isDeletion, isTrue);
    });
  });

  group('formatTargets', () {
    test('agrupa em diretórios que não contêm caminhos excluídos', () {
      expect(
        formatTargets(<String>[
          'lib/home/a.dart',
          'lib/home/b/c.dart',
          'lib/core/utils/x.dart',
          'lib/core/api/api_client_interceptor.dart',
          'lib/core/api/generated/app_api.dart',
          'lib/main_dev.dart',
          'test/home/a_test.dart',
          'scripts/check.dart',
        ]),
        <String>[
          'lib/core/api/api_client_interceptor.dart',
          'lib/core/utils',
          'lib/home',
          'lib/main_dev.dart',
          'scripts',
          'test',
        ],
      );
    });
  });

  test('chunk divide em lotes sem perder itens', () {
    final List<String> items = List<String>.generate(5, (int i) => '$i');
    expect(chunk(items, size: 2), <List<String>>[
      <String>['0', '1'],
      <String>['2', '3'],
      <String>['4'],
    ]);
  });
}
