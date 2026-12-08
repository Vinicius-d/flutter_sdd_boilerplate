// Artefatos e gates exigidos por estado da spec (constituição SDD).
import 'dart:io';

import 'package:path/path.dart' as p;

import 'diagnostic.dart';
import 'markdown.dart';

/// Estados em ordem de progressão; `superseded`/`abandoned` são terminais.
const List<String> progressionStates = <String>[
  'draft',
  'specified',
  'clarified',
  'planned',
  'implementing',
  'validating',
  'validated',
];

const List<String> terminalStates = <String>['superseded', 'abandoned'];

/// Campo de `validation.md` que declara publicação, release e dados de produção.
const String publicationField = 'Publicação e dados de produção';

class SpecEntry {
  const SpecEntry({
    required this.directory,
    required this.file,
    required this.data,
    required this.body,
  });

  final String directory;
  final String file;
  final Map<dynamic, dynamic> data;
  final String body;

  String get status => data['status'] as String;
}

class _Artifact {
  const _Artifact(this.file, this.text);

  final String file;
  final String text;
}

bool _approvedGate(String text, int number) {
  final String gate = section(text, RegExp('Gate $number\\b'));
  final String artifacts = field(gate, 'Artefatos(?: aprovados)?');
  final List<String> requiredFields = <String>[
    'Aprovador',
    'Referência',
    if (number == 1) 'Observações' else 'Exceções',
  ];
  final List<String> requiredArtifacts = number == 1
      ? <String>['spec.md', 'clarification.md']
      : <String>['plan.md', 'tasks.md'];
  return RegExp(
        r'^aprovado\b',
        caseSensitive: false,
      ).hasMatch(field(gate, 'Status')) &&
      dateField(gate) &&
      requiredFields.every((String key) => substantive(field(gate, key))) &&
      requiredArtifacts.every(artifacts.contains);
}

bool _constitutionCheck(String plan, RegExp heading) {
  final String body = section(plan, heading);
  return RegExp(r'\|\s*PASS\s*\|').hasMatch(body) &&
      !RegExp(r'\|\s*FAIL\s*\|').hasMatch(body);
}

void checkState(SpecEntry spec, DiagnosticSink sink) {
  void error(String rule, String message, [String? target]) =>
      sink.report(target ?? spec.file, rule, message);

  if (terminalStates.contains(spec.status)) {
    final String justification = section(
      spec.body,
      RegExp(spec.status == 'superseded' ? 'Substituição' : 'Abandono'),
    );
    final List<dynamic> related =
        (spec.data['related_specs'] as List<dynamic>?) ?? <dynamic>[];
    if (!substantive(justification) ||
        justification.trim().length < 20 ||
        (spec.status == 'superseded' && related.isEmpty)) {
      error(
        'justification',
        'Justificativa substantiva e relações aplicáveis são obrigatórias fora de fences.',
      );
    }
    return;
  }

  final int level = progressionStates.indexOf(spec.status);

  _Artifact load(String name) {
    final String path = p.join(spec.directory, name);
    if (FileSystemEntity.isLinkSync(path)) {
      error('artifact', 'Artefato governado não pode ser symlink.', path);
      return _Artifact(path, '');
    }
    if (!FileSystemEntity.isFileSync(path)) {
      error('artifact', 'Artefato obrigatório ausente: $name.', path);
      return _Artifact(path, '');
    }
    return _Artifact(path, withoutFences(File(path).readAsStringSync()));
  }

  if (level >= 1) {
    final _Artifact checklist = load('checklists/specification.md');
    final String text = clean(checklist.text);
    final String result = field(section(text, RegExp('Resultado')), 'Status');
    final bool reviewed =
        substantive(field(text, 'Revisor')) && dateField(text);
    if (!RegExp(
          r'^-\s*\[x\]',
          multiLine: true,
          caseSensitive: false,
        ).hasMatch(text) ||
        RegExp(r'^\s*-\s*\[ \]', multiLine: true).hasMatch(text) ||
        !RegExp(r'^aprovad[ao]\b', caseSensitive: false).hasMatch(result) ||
        !reviewed) {
      error(
        'checklist',
        'Checklist deve estar concluída, aprovada, com revisor e data.',
        checklist.file,
      );
    }
  }

  if (level >= 2) {
    final _Artifact clarification = load('clarification.md');
    if (!_approvedGate(clarification.text, 1)) {
      error(
        'gate-1',
        'Gate 1 exige aprovação, data e campos completos.',
        clarification.file,
      );
    }
  }

  if (level < 3) return;

  final _Artifact plan = load('plan.md');
  if (!_constitutionCheck(
        plan.text,
        RegExp(r'Constitution Check.*pr[eé]', caseSensitive: false),
      ) ||
      !_constitutionCheck(
        plan.text,
        RegExp(r'Constitution Check.*p[oó]s', caseSensitive: false),
      )) {
    error(
      'constitution-check',
      'Plano exige Constitution Check antes e depois do design, com PASS e sem FAIL.',
      plan.file,
    );
  }

  final _Artifact tasks = load('tasks.md');
  if (!_approvedGate(tasks.text, 2)) {
    error(
      'gate-2',
      'Gate 2 exige plano e tarefas aprovados com exceções registradas.',
      tasks.file,
    );
  }
  final String consistency = section(
    tasks.text,
    RegExp('Análise de consistência'),
  );
  if (!RegExp(
        r'^aprovada\b',
        caseSensitive: false,
      ).hasMatch(field(consistency, 'Status')) ||
      !<String>[
        'Revisor',
        'Lacunas',
      ].every((String key) => substantive(field(consistency, key))) ||
      !dateField(consistency)) {
    error(
      'consistency',
      'Análise de consistência aprovada, com revisor, data e lacunas, é obrigatória.',
      tasks.file,
    );
  }

  final List<String> functional = RegExp(
    r'^\s*-\s+\*?\*?(FR-\d+)\*?\*?:',
    multiLine: true,
  ).allMatches(spec.body).map((RegExpMatch m) => m.group(1)!).toList();
  final List<String> taskLines = tasks.text
      .split('\n')
      .where(
        (String line) => RegExp(r'^\s*-\s+\[[ xX]\]\s+T\d+\b').hasMatch(line),
      )
      .toList();
  for (final String requirement in functional) {
    final bool covered = taskLines.any(
      (String line) => RegExp(r'\[([^\]]+)\]')
          .allMatches(line)
          .any(
            (RegExpMatch tag) =>
                tag.group(1)!.split(RegExp(r'\s*,\s*')).contains(requirement),
          ),
    );
    if (!covered) {
      error('task-coverage', '$requirement sem tarefa formal.', tasks.file);
    }
  }

  if (level < 5) return;

  if (taskLines.any((String line) => RegExp(r'^\s*-\s+\[ \]').hasMatch(line))) {
    error(
      'task-completion',
      'Validating/validated exigem todas as tarefas concluídas.',
      tasks.file,
    );
  }
  final _Artifact validation = load('validation.md');
  if (level < 6) return;

  final String evidence = section(
    validation.text,
    RegExp('Evidências por requisito'),
  );
  for (final String requirement in functional) {
    final List<String> rows = evidence
        .split('\n')
        .where(
          (String line) => RegExp('^\\|\\s*$requirement\\s*\\|').hasMatch(line),
        )
        .toList();
    final List<String> cells = rows.isEmpty
        ? <String>[]
        : rows.first.split(RegExp(r'(?<!\\)\|')).map(clean).toList();
    // `| a | b |` gera células vazias nas pontas.
    final List<String> inner = cells.length >= 2
        ? cells.sublist(1, cells.length - 1)
        : <String>[];
    if (rows.length != 1 ||
        inner.length != 4 ||
        inner[3] != 'PASS' ||
        !substantive(inner[1]) ||
        !substantive(inner[2])) {
      error(
        'evidence-coverage',
        '$requirement exige exatamente uma linha própria PASS com tarefa e evidência preenchidas sem placeholders.',
        validation.file,
      );
    }
  }

  final String state = section(validation.text, RegExp(r'^##\s+Estado\b'));
  if (!<String>[
        'Spec',
        'Status',
        'Constituição',
        'Executor/revisor',
        'Commit',
      ].every((String key) => substantive(field(state, key))) ||
      !dateField(state) ||
      field(state, 'Constituição') != spec.data['constitution_version'] ||
      !RegExp(r'^aprovado\b').hasMatch(field(state, 'Status')) ||
      !substantive(field(validation.text, publicationField))) {
    error(
      'validation-state',
      'Estado de validação e declaração de publicação/dados de produção devem estar completos.',
      validation.file,
    );
  }

  final String gate = section(validation.text, RegExp(r'Gate 3\b'));
  if (!<String>[
        'aprovado',
        'aprovado com risco aceito',
      ].contains(field(gate, 'Veredito')) ||
      !dateField(gate) ||
      !<String>[
        'Aprovador',
        'Escopo aprovado',
        'Riscos aceitos',
        'Observações',
      ].every((String key) => substantive(field(gate, key)))) {
    error(
      'gate-3',
      'Gate 3 exige veredito aprovado e campos completos.',
      validation.file,
    );
  }
}
