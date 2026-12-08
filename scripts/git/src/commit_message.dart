// Validação de Conventional Commits, sem I/O (testada em
// test/scripts/git/commit_message_test.dart).

/// Tipos aceitos, como no histórico e no AGENTS.md.
const List<String> commitTypes = <String>[
  'feat',
  'fix',
  'refactor',
  'test',
  'docs',
  'chore',
  'ci',
  'build',
  'perf',
  'style',
  'revert',
];

const int maxHeaderLength = 100;

final RegExp _header = RegExp(
  '^(${commitTypes.join('|')})(\\([a-z0-9._/-]+\\))?!?: \\S.*\$',
);

/// Mensagens geradas pelo Git que não seguem o formato.
final RegExp _generated = RegExp(
  r'^(Merge |Revert "|fixup! |squash! |amend! )',
);

/// Primeira linha que não é comentário do editor do Git.
String headerOf(String message) => message
    .split(RegExp(r'\r?\n'))
    .firstWhere(
      (String line) => line.trim().isNotEmpty && !line.startsWith('#'),
      orElse: () => '',
    )
    .trimRight();

/// Erro de validação, ou `null` quando a mensagem é válida.
String? validateCommitMessage(String message) {
  final String header = headerOf(message);
  if (header.isEmpty) return 'Mensagem de commit vazia.';
  if (_generated.hasMatch(header)) return null;
  if (!_header.hasMatch(header)) {
    return 'Cabeçalho fora do padrão Conventional Commits: "$header".\n'
        'Use: tipo(escopo opcional): descrição — tipos: ${commitTypes.join(', ')}.';
  }
  if (header.length > maxHeaderLength) {
    return 'Cabeçalho com ${header.length} caracteres (máximo $maxHeaderLength).';
  }
  return null;
}
