// Contrato único dos quality gates: o desenvolvedor, o hook de pré-push e o
// CI (pr-gate) executam este mesmo script. Gate novo nasce aqui, reproduzível
// localmente, antes de entrar no workflow.
//
//   dart run scripts/quality/check.dart static [--base <ref>]
//   dart run scripts/quality/check.dart all    [--base <ref>]
//   dart run scripts/quality/check.dart build
//   dart run scripts/quality/check.dart static --pre-push   (usado pelo hook)
//
// Os checks são somente leitura sobre arquivos versionados. As únicas escritas
// são o código gerado não versionado: slang (lib/generated/), client OpenAPI
// (lib/core/api/generated/) e os .g.dart.
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import '../architecture/src/check_architecture.dart';
import '../architecture/src/rules.dart';
import '../bootstrap/src/check_bootstrap.dart';
import '../openapi/src/check_contract.dart';
import '../openapi/src/contract.dart';
import '../sdd/src/catalog.dart';
import '../sdd/src/diagnostic.dart';
import 'src/changes.dart';

const String _usage = '''
Uso: dart run scripts/quality/check.dart <static|all|build> [opções]

  static        format (todos os .dart), SDD, bootstrap, arquitetura, contrato,
                i18n (slang), codegen e flutter analyze
  all           static + flutter test
  build         slang + flutter build apk --debug --flavor dev (sem android/key.properties,
                assina com a debug.keystore padrão)

  --base <ref>  compara com o merge-base de <ref>, como o pr-gate (padrão: commits
                ainda não publicados em nenhuma branch remota + árvore de trabalho)
  --pre-push    lê do stdin os refs enviados pelo git (uso do hook)''';

const String _bypassHint =
    'Para enviar mesmo assim: git push --no-verify (o pr-gate remoto continua valendo).';

final String _root = p.dirname(
  p.dirname(p.dirname(Platform.script.toFilePath())),
);

class _Step {
  const _Step(this.id, this.label, this.run);

  final String id;
  final String label;
  final Future<bool> Function() run;
}

class _Failure implements Exception {
  const _Failure(this.message);

  final String message;
}

String _git(List<String> args) {
  final ProcessResult result = Process.runSync(
    'git',
    <String>['-c', 'core.quotepath=false', ...args],
    workingDirectory: _root,
    stdoutEncoding: utf8,
    stderrEncoding: utf8,
  );
  if (result.exitCode != 0) {
    throw _Failure(
      'git ${args.join(' ')}: ${(result.stderr as String).trim()}',
    );
  }
  return result.stdout as String;
}

List<String> _lines(String text) => text
    .split(RegExp(r'\r?\n'))
    .map((String line) => line.trim())
    .where((String line) => line.isNotEmpty)
    .toList();

String _mergeBase(String ref, String head) {
  try {
    return _git(<String>['merge-base', ref, head]).trim();
  } on _Failure {
    throw _Failure(
      'Não foi possível resolver a base "$ref". Rode git fetch origin ou informe --base <ref>.',
    );
  }
}

/// Arquivos dos commits alcançáveis por [sha] que ainda não estão em nenhuma
/// branch remota: o que este clone introduz, sem herdar a dívida de branches
/// já publicadas (por exemplo, uma release criada a partir da main).
List<String> _changedInUnpublishedCommits(String sha) => _lines(
  _git(<String>[
    'log',
    '--name-only',
    '--format=',
    '--diff-filter=ACMR',
    sha,
    '--not',
    '--remotes',
  ]),
);

/// Repositório sem nenhum commit (logo após `git init`).
bool _hasHead() {
  try {
    _git(<String>['rev-parse', '--verify', '--quiet', 'HEAD']);
    return true;
  } on _Failure {
    return false;
  }
}

/// Mudanças não commitadas e arquivos não rastreados.
List<String> _changedInWorkingTree() => !_hasHead()
    ? <String>[
        ..._lines(_git(<String>['ls-files', '--cached'])),
        ..._lines(_git(<String>['ls-files', '--others', '--exclude-standard'])),
      ]
    : <String>[
        ..._lines(
          _git(<String>['diff', '--name-only', '--diff-filter=ACMR', 'HEAD']),
        ),
        ..._lines(_git(<String>['ls-files', '--others', '--exclude-standard'])),
      ];

/// Arquivos alterados (adicionados, copiados, modificados ou renomeados).
/// Com [baseRef], compara com o merge-base dele, como o pr-gate; sem ele,
/// considera os commits não publicados e a árvore de trabalho.
List<String> _changedLocally(String? baseRef) {
  final Set<String> files = <String>{..._changedInWorkingTree()};
  if (!_hasHead()) return files.toList()..sort();
  if (baseRef != null) {
    final String base = _mergeBase(baseRef, 'HEAD');
    files.addAll(
      _lines(_git(<String>['diff', '--name-only', '--diff-filter=ACMR', base])),
    );
  } else {
    files.addAll(_changedInUnpublishedCommits('HEAD'));
  }
  return files.toList()..sort();
}

/// Arquivos dos commits enviados no push (stdin do hook `pre-push`).
List<String>? _changedInPush() {
  final StringBuffer input = StringBuffer();
  String? line;
  while ((line = stdin.readLineSync()) != null) {
    input.writeln(line);
  }
  final List<PushUpdate> updates = parsePushLines(input.toString())
      .where((PushUpdate update) => !update.isDeletion)
      .toList();
  if (updates.isEmpty) return null;
  final Set<String> files = <String>{};
  for (final PushUpdate update in updates) {
    bool remoteKnown = !update.isNewBranch;
    if (remoteKnown) {
      try {
        _git(<String>['cat-file', '-e', '${update.remoteSha}^{commit}']);
      } on _Failure {
        remoteKnown = false;
      }
    }
    // Branch nova ou ref remota desconhecida: só os commits que nenhuma
    // branch remota contém.
    files.addAll(
      remoteKnown
          ? _lines(
              _git(<String>[
                'diff',
                '--name-only',
                '--diff-filter=ACMR',
                update.remoteSha,
                update.localSha,
              ]),
            )
          : _changedInUnpublishedCommits(update.localSha),
    );
  }
  return files.toList()..sort();
}

Future<bool> _tool(String executable, List<String> args) async {
  final Process process = await Process.start(
    executable,
    args,
    workingDirectory: _root,
    mode: ProcessStartMode.inheritStdio,
    // `flutter` é um .bat no Windows e só inicia via shell.
    runInShell: Platform.isWindows,
  );
  return await process.exitCode == 0;
}

/// [files] são arquivos ou diretórios (ver `formatTargets`).
Future<bool> _format(List<String> files) async {
  final List<String> existing = files
      .where(
        (String file) =>
            FileSystemEntity.typeSync(p.join(_root, file)) !=
            FileSystemEntityType.notFound,
      )
      .toList();
  if (existing.isEmpty) {
    stdout.writeln('  Nenhum arquivo .dart a verificar.');
    return true;
  }
  stdout.writeln('  ${existing.length} alvo(s): ${existing.join(', ')}');
  bool ok = true;
  for (final List<String> batch in chunk(existing)) {
    ok =
        await _tool('dart', <String>[
          'format',
          '--output=none',
          '--set-exit-if-changed',
          ...batch,
        ]) &&
        ok;
  }
  if (!ok) {
    stdout.writeln('  Corrija com: dart format <arquivos listados acima>');
  }
  return ok;
}

/// O client OpenAPI (`lib/core/api/generated/`) e os `.g.dart` não são
/// versionados: são recriados do snapshot antes da análise, dos testes e do
/// build (swagger_parser + build_runner).
final _Step _codegenStep = _Step(
  'codegen',
  'Código gerado: client OpenAPI e build_runner',
  () => _tool('dart', <String>['run', 'scripts/openapi/generate.dart']),
);

bool _contract() {
  final ContractReport report = checkContract(
    _root,
    backendContract: backendContractPath(_root, null),
  );
  for (final String warning in report.warnings) {
    stdout.writeln('  AVISO: $warning');
  }
  for (final String error in report.errors) {
    stderr.writeln('  $error');
  }
  if (report.errors.isEmpty) {
    stdout.writeln('  Snapshot do contrato normalizado.');
  }
  return report.errors.isEmpty;
}

bool _architecture() {
  final List<ArchitectureViolation> violations = checkArchitecture(_root);
  for (final ArchitectureViolation violation in violations) {
    stderr.writeln('  $violation');
  }
  if (violations.isEmpty) {
    stdout.writeln('  Camadas e composition roots válidos.');
  }
  return violations.isEmpty;
}

bool _bootstrap() {
  final BootstrapReport report = checkBootstrap(_root);
  printBootstrapReport(report, indent: '  ');
  return report.ok;
}

bool _sdd(List<String> markdown) {
  final List<String> existing = markdown
      .where((String file) => File(p.join(_root, file)).existsSync())
      .toList();
  final List<SddDiagnostic> diagnostics = checkCatalog(
    _root,
    extraFiles: existing,
  );
  for (final SddDiagnostic diagnostic in diagnostics) {
    stderr.writeln('  $diagnostic');
  }
  if (diagnostics.isEmpty) {
    stdout.writeln(
      '  Catálogo, estados, gates, cobertura e links válidos '
      '(${existing.length} documento(s) alterado(s) verificados).',
    );
  }
  return diagnostics.isEmpty;
}

Future<int> main(List<String> args) async {
  if (args.isEmpty ||
      !<String>['static', 'all', 'build'].contains(args.first)) {
    stderr.writeln(_usage);
    return exitCode = 2;
  }
  final String mode = args.first;
  final bool prePush = args.contains('--pre-push');
  final int baseIndex = args.indexOf('--base');
  if (baseIndex >= 0 && baseIndex + 1 >= args.length) {
    stderr.writeln(_usage);
    return exitCode = 2;
  }
  final String? baseRef = baseIndex >= 0 ? args[baseIndex + 1] : null;

  final List<_Step> steps = <_Step>[];
  try {
    if (mode != 'build') {
      final List<String>? changed = prePush
          ? _changedInPush()
          : _changedLocally(baseRef);
      if (changed == null) {
        stdout.writeln(
          'check: nada a verificar neste envio (somente remoções).',
        );
        return exitCode = 0;
      }
      // O repositório inteiro está formatado: o gate vale para todos os .dart
      // versionados e para os novos ainda não rastreados.
      final List<String> dartFiles = formatTargets(<String>[
        ..._lines(_git(<String>['ls-files', '*.dart'])),
        ...changed,
      ]);
      steps.addAll(<_Step>[
        _Step('format', 'Formatação (dart format)', () => _format(dartFiles)),
        _Step(
          'sdd',
          'SDD: catálogo, gates e links',
          () async => _sdd(markdownFilesToCheck(changed)),
        ),
        _Step(
          'bootstrap',
          'Bootstrap: marcadores TODO(bootstrap)',
          () async => _bootstrap(),
        ),
        _Step(
          'architecture',
          'Arquitetura: camadas e service locator',
          () async => _architecture(),
        ),
        _Step(
          'contract',
          'Contrato OpenAPI: snapshot normalizado',
          () async => _contract(),
        ),
        _Step(
          'i18n',
          'i18n: gerar strings (dart run slang)',
          () => _tool('dart', <String>['run', 'slang']),
        ),
        _codegenStep,
        _Step(
          'analyze',
          'Análise estática (flutter analyze)',
          () => _tool('flutter', <String>['analyze']),
        ),
      ]);
    }
    if (mode == 'all') {
      if (!File(p.join(_root, '.env')).existsSync()) {
        throw const _Failure(
          '.env ausente: o pubspec o declara como asset e os testes não compilam sem ele. '
          'Crie a partir do template: cp .env.example .env',
        );
      }
      steps.add(
        _Step(
          'test',
          'Testes (flutter test)',
          () => _tool('flutter', <String>['test']),
        ),
      );
    }
    if (mode == 'build') {
      // lib/generated/ não é versionado: sem o slang o app não compila.
      steps.add(
        _Step(
          'i18n',
          'i18n: gerar strings (dart run slang)',
          () => _tool('dart', <String>['run', 'slang']),
        ),
      );
      steps.add(_codegenStep);
      steps.add(
        _Step(
          'build',
          'Build Android dev (flutter build apk --debug --flavor dev)',
          () => _tool('flutter', <String>[
            'build',
            'apk',
            '--debug',
            '--flavor',
            'dev',
            '-t',
            'lib/main_dev.dart',
          ]),
        ),
      );
    }
  } on _Failure catch (failure) {
    stderr.writeln('check: ${failure.message}');
    if (prePush) stderr.writeln(_bypassHint);
    return exitCode = 1;
  }

  final Stopwatch total = Stopwatch()..start();
  final List<String> passed = <String>[];
  for (int index = 0; index < steps.length; index++) {
    final _Step step = steps[index];
    stdout.writeln('check [${index + 1}/${steps.length}] ${step.label}');
    final Stopwatch watch = Stopwatch()..start();
    final bool ok = await step.run();
    final String seconds = (watch.elapsedMilliseconds / 1000).toStringAsFixed(
      1,
    );
    if (!ok) {
      stderr.writeln('check: FALHOU em "${step.label}" (${seconds}s).');
      stderr.writeln('  Os passos seguintes não foram executados.');
      if (prePush) stderr.writeln(_bypassHint);
      return exitCode = 1;
    }
    passed.add(step.id);
    stdout.writeln('check: ok (${seconds}s).');
  }
  final String seconds = (total.elapsedMilliseconds / 1000).toStringAsFixed(1);
  stdout.writeln(
    'check $mode: ${passed.length} passo(s) aprovados em ${seconds}s: ${passed.join(', ')}.',
  );
  return exitCode = 0;
}
