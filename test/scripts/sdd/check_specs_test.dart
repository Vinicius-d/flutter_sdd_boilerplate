import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../../../scripts/sdd/src/catalog.dart';
import '../../../scripts/sdd/src/diagnostic.dart';
import '../../../scripts/sdd/src/links.dart';
import '../../../scripts/sdd/src/markdown.dart';

const String _id = '2026-10-22-quality-checker-validar-estrutura';

String _frontmatter({
  String id = _id,
  String status = 'draft',
  String createdAt = '2026-10-22',
  String updatedAt = '2026-10-22',
  String constitution = '1.0.0',
  String summary = 'Validar a estrutura do catálogo.',
  String relatedSpecs = '[]',
}) =>
    '''
---
id: $id
title: Validar estrutura
slug: quality-checker-validar-estrutura
strategy: sdd
domain: quality
capability: checker
objective: validar-estrutura
status: $status
summary: $summary
owners:
  - maintainer
reviewers: []
aliases:
  - checker
code_paths:
  - scripts/sdd/
related_specs: $relatedSpecs
supersedes: []
branch: null
constitution_version: $constitution
created_at: $createdAt
updated_at: $updatedAt
---
''';

const String _specBody = '''
# Validar estrutura

## Requisitos funcionais

- **FR-001:** O checker DEVE validar a estrutura.
''';

const String _checklist = '''
# Checklist

- **Revisor:** maintainer
- **Data:** `2026-10-22`

- [x] Item concluído.

## Resultado

- **Status:** aprovado
- **Pendências/justificativas:** nenhuma
''';

const String _clarification = '''
# Clarificação

## Gate 1 — Clarificação aprovada

- **Status:** aprovado
- **Aprovador:** maintainer
- **Data:** `2026-10-22`
- **Artefatos aprovados:** `spec.md`, `clarification.md`
- **Referência:** sessão de 2026-10-22
- **Observações:** nenhuma
''';

const String _plan = '''
# Plano

## Constitution Check — pré-design

| Princípio | Resultado | Evidência |
| --- | --- | --- |
| I | PASS | ok |

## Constitution Check — pós-design

| Princípio | Resultado | Evidência |
| --- | --- | --- |
| I | PASS | ok |
''';

String _tasks({bool done = true, String requirement = 'FR-001'}) =>
    '''
# Tarefas

- [${done ? 'x' : ' '}] T001 [US-001] [$requirement] Implementar em scripts/sdd/

## Análise de consistência

- **Status:** aprovada
- **Revisor:** maintainer
- **Data:** `2026-10-22`
- **Lacunas:** nenhuma

## Gate 2 — Plano e tarefas aprovados

- **Status:** aprovado
- **Aprovador:** maintainer
- **Data:** `2026-10-22`
- **Artefatos aprovados:** `plan.md`, `tasks.md`
- **Referência:** sessão de 2026-10-22
- **Exceções:** nenhuma
''';

String _validation({String evidence = '| FR-001 | T001 | teste | PASS |'}) =>
    '''
# Validação

## Estado

- **Spec:** `spec.md`
- **Status:** aprovado
- **Constituição:** 1.0.0
- **Data:** `2026-10-22`
- **Executor/revisor:** maintainer
- **Commit:** abc1234

## Evidências por requisito

| Requisito | Tarefas | Evidência | Resultado |
| --- | --- | --- | --- |
$evidence

## Validações estruturais e documentais

- **Publicação e dados de produção:** nenhuma publicação executada.

## Gate 3 — Convergência validada

- **Veredito:** aprovado
- **Aprovador:** maintainer
- **Data:** `2026-10-22`
- **Escopo aprovado:** FR-001
- **Riscos aceitos:** nenhum
- **Observações:** nenhuma
''';

class _Fixture {
  _Fixture() : root = Directory.systemTemp.createTempSync('sdd_checker_').path {
    write(constitutionPath, '# Constituição\n\n**Versão:** 1.0.0\n');
    write('specs/README.md', '# Catálogo\n');
  }

  final String root;

  void write(String relative, String content) {
    final File file = File(p.join(root, relative));
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(content);
  }

  void spec(String status, {String? frontmatter, Map<String, String>? files}) {
    write(
      'specs/$_id/spec.md',
      (frontmatter ?? _frontmatter(status: status)) + _specBody,
    );
    final Map<String, String> artifacts = <String, String>{
      'checklists/specification.md': _checklist,
      'clarification.md': _clarification,
      'plan.md': _plan,
      'tasks.md': _tasks(),
      'validation.md': _validation(),
      ...?files,
    };
    artifacts.forEach((String name, String content) {
      if (content.isNotEmpty) write('specs/$_id/$name', content);
    });
  }

  List<String> rules({List<String> extraFiles = const <String>[]}) =>
      checkCatalog(
        root,
        extraFiles: extraFiles,
      ).map((SddDiagnostic d) => d.rule).toList();

  void dispose() => Directory(root).deleteSync(recursive: true);
}

void main() {
  late _Fixture fixture;

  setUp(() => fixture = _Fixture());
  tearDown(() => fixture.dispose());

  group('markdown', () {
    test('isDate aceita somente datas reais do calendário', () {
      expect(isDate('2028-02-29'), isTrue);
      expect(isDate('2026-02-29'), isFalse);
      expect(isDate('2026-13-01'), isFalse);
      expect(isDate('AAAA-MM-DD'), isFalse);
    });

    test('substantive rejeita placeholders de template', () {
      expect(substantive('maintainer'), isTrue);
      expect(substantive('<pessoa ou função>'), isFalse);
      expect(substantive('TODO'), isFalse);
      expect(substantive('   '), isFalse);
    });

    test('field lê valor e ignora o que está em fences', () {
      const String text =
          '- **Status:** aprovado\n```\n- **Data:** 2020-01-01\n```\n';
      expect(field(text, 'Status'), 'aprovado');
      expect(section('## A\n\n```\n## B\n```\nfim', RegExp('A')), 'fim');
    });

    test('headings gera âncoras no estilo do GitHub', () {
      expect(
        headings(
          '# Fase: Especificação\n## Gate 1 — Aprovada\n## Gate 1 — Aprovada',
        ),
        <String>[
          'fase-especificação',
          'gate-1--aprovada',
          'gate-1--aprovada-1',
        ],
      );
    });
  });

  group('catálogo', () {
    test('spec validated completa passa sem diagnósticos', () {
      fixture.spec('validated');
      expect(fixture.rules(), isEmpty);
    });

    test('catálogo vazio com constituição é válido', () {
      expect(fixture.rules(), isEmpty);
    });

    test('identidade divergente entre pasta, id e criação falha', () {
      fixture.spec('draft', frontmatter: _frontmatter(createdAt: '2026-10-21'));
      expect(fixture.rules(), contains('identity'));
    });

    test('data de criação inválida no calendário falha', () {
      fixture.spec('draft', frontmatter: _frontmatter(createdAt: '2026-02-30'));
      expect(fixture.rules(), contains('identity'));
    });

    test('campo obrigatório com placeholder falha', () {
      fixture.spec('draft', frontmatter: _frontmatter(summary: '<resumo>'));
      expect(fixture.rules(), contains('metadata'));
    });

    test('versão constitucional divergente sem adoção aprovada falha', () {
      fixture.spec('draft', frontmatter: _frontmatter(constitution: '0.9.0'));
      expect(fixture.rules(), contains('metadata'));
    });

    test('relação para spec inexistente falha', () {
      fixture.spec(
        'draft',
        frontmatter: _frontmatter(
          relatedSpecs: '[2026-01-01-outra-spec-inexistente]',
        ),
      );
      expect(fixture.rules(), contains('relation'));
    });

    test('specified exige checklist concluída e aprovada', () {
      fixture.spec(
        'specified',
        files: <String, String>{
          'checklists/specification.md': _checklist.replaceFirst('[x]', '[ ]'),
        },
      );
      expect(fixture.rules(), contains('checklist'));
    });

    test('clarified exige Gate 1 aprovado', () {
      fixture.spec(
        'clarified',
        files: <String, String>{
          'clarification.md': _clarification.replaceFirst(
            'aprovado',
            'pendente',
          ),
        },
      );
      expect(fixture.rules(), contains('gate-1'));
    });

    test('planned exige FR coberto por tarefa formal', () {
      fixture.spec(
        'planned',
        files: <String, String>{'tasks.md': _tasks(requirement: 'FR-002')},
      );
      expect(fixture.rules(), contains('task-coverage'));
    });

    test('planned rejeita Constitution Check com FAIL', () {
      fixture.spec(
        'planned',
        files: <String, String>{
          'plan.md': _plan.replaceFirst('| PASS |', '| FAIL |'),
        },
      );
      expect(fixture.rules(), contains('constitution-check'));
    });

    test('validating exige todas as tarefas concluídas', () {
      fixture.spec(
        'validating',
        files: <String, String>{'tasks.md': _tasks(done: false)},
      );
      expect(fixture.rules(), contains('task-completion'));
    });

    test('validated exige uma linha PASS por FR', () {
      fixture.spec(
        'validated',
        files: <String, String>{
          'validation.md': _validation(
            evidence: '| FR-001 | T001 | teste | BLOCKED |',
          ),
        },
      );
      expect(fixture.rules(), contains('evidence-coverage'));
    });

    test('validated exige declaração de publicação e Gate 3 aprovado', () {
      fixture.spec(
        'validated',
        files: <String, String>{
          'validation.md': _validation()
              .replaceFirst(
                '- **Publicação e dados de produção:** nenhuma publicação executada.\n',
                '',
              )
              .replaceFirst(
                '- **Veredito:** aprovado',
                '- **Veredito:** pendente',
              ),
        },
      );
      expect(
        fixture.rules(),
        containsAll(<String>['validation-state', 'gate-3']),
      );
    });

    test('superseded exige justificativa e relação', () {
      fixture.spec(
        'superseded',
        frontmatter: _frontmatter(status: 'superseded'),
      );
      expect(fixture.rules(), contains('justification'));
    });
  });

  group('links', () {
    test('link local inexistente e fragmento inexistente falham', () {
      fixture.write('docs/guia.md', '# Guia\n\n## Seção válida\n');
      fixture.write(
        'AGENTS.md',
        '[ok](docs/guia.md#seção-válida) [quebrado](docs/nada.md) '
            '[âncora](docs/guia.md#inexistente) [externo](https://example.com) `[código](x.md)`',
      );
      final List<SddDiagnostic> diagnostics = checkCatalog(
        fixture.root,
        extraFiles: <String>['AGENTS.md'],
      );
      expect(diagnostics.map((SddDiagnostic d) => d.message), <String>[
        'Destino local inexistente: docs/nada.md.',
        'Fragmento inexistente: docs/guia.md#inexistente.',
      ]);
    });

    test('referência Markdown indefinida falha', () {
      fixture.write('AGENTS.md', 'Veja [o guia][guia].\n');
      expect(fixture.rules(extraFiles: <String>['AGENTS.md']), <String>[
        'link',
      ]);
    });

    test('documento extra ausente é reportado', () {
      expect(fixture.rules(extraFiles: <String>['NADA.md']), <String>[
        'artifact',
      ]);
    });
  });

  test('catálogo real do repositório é válido', () {
    final List<SddDiagnostic> diagnostics = checkCatalog(
      Directory.current.path,
      extraFiles: <String>['AGENTS.md', 'CLAUDE.md'],
    );
    expect(diagnostics.map((SddDiagnostic d) => d.toString()), isEmpty);
  });
}
