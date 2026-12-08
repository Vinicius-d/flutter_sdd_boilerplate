// Lógica pura do gate de qualidade (sem I/O), testada em
// test/scripts/quality/changes_test.dart.

/// Código gerado pelo slang: não é formatado nem editado à mão.
const String generatedPrefix = 'lib/generated/';

/// Templates SDD contêm placeholders e links ilustrativos intencionais.
const String sddTemplatesPrefix = 'docs/development-strategies/sdd/templates/';

/// Diretórios locais de agentes e builds nunca entram nos gates.
const List<String> ignoredPrefixes = <String>[
  '.claude/',
  '.dart_tool/',
  'build/',
  generatedPrefix,
  // Client OpenAPI: escrito só pelo sync e conferido pelo passo `contract`.
  'lib/core/api/generated/',
];

bool _ignored(String file) =>
    ignoredPrefixes.any((String prefix) => file.startsWith(prefix));

/// Arquivos `.dart` alterados sujeitos ao `dart format`.
List<String> dartFilesToFormat(Iterable<String> changed) =>
    changed
        .where((String file) => file.endsWith('.dart') && !_ignored(file))
        .toSet()
        .toList()
      ..sort();

/// Alvos mínimos para o `dart format`: o diretório mais alto de cada arquivo
/// que não contém nenhum caminho excluído; um processo só em vez de um por
/// lote de arquivos.
List<String> formatTargets(Iterable<String> files) {
  bool containsIgnored(String directory) =>
      ignoredPrefixes.any((String prefix) => prefix.startsWith('$directory/'));
  final Set<String> targets = <String>{};
  for (final String file in dartFilesToFormat(files)) {
    final List<String> parts = file.split('/');
    String target = file;
    for (int depth = 1; depth < parts.length; depth++) {
      final String directory = parts.take(depth).join('/');
      if (!containsIgnored(directory)) {
        target = directory;
        break;
      }
    }
    targets.add(target);
  }
  return targets.toList()..sort();
}

/// Documentos `.md` alterados cujos links o checker SDD verifica.
List<String> markdownFilesToCheck(Iterable<String> changed) =>
    changed
        .where(
          (String file) =>
              file.endsWith('.md') &&
              !file.startsWith(sddTemplatesPrefix) &&
              !_ignored(file),
        )
        .toSet()
        .toList()
      ..sort();

/// Linha do stdin do hook `pre-push`:
/// `<local ref> <local sha> <remote ref> <remote sha>`.
class PushUpdate {
  const PushUpdate(
    this.localRef,
    this.localSha,
    this.remoteRef,
    this.remoteSha,
  );

  final String localRef;
  final String localSha;
  final String remoteRef;
  final String remoteSha;

  static bool isZero(String sha) => RegExp(r'^0+$').hasMatch(sha);

  /// Remoção de branch remota: nada a verificar.
  bool get isDeletion => isZero(localSha);

  /// Branch nova no remoto: a base precisa ser calculada (merge-base).
  bool get isNewBranch => isZero(remoteSha);
}

List<PushUpdate> parsePushLines(String text) => text
    .split(RegExp(r'\r?\n'))
    .map((String line) => line.trim().split(RegExp(r'\s+')))
    .where((List<String> fields) => fields.length == 4)
    .map((List<String> f) => PushUpdate(f[0], f[1], f[2], f[3]))
    .toList();

/// Divide argumentos em lotes para não exceder o limite de linha de comando
/// do Windows (cerca de 8 mil caracteres no `cmd.exe`).
List<List<String>> chunk(List<String> items, {int size = 80}) => <List<String>>[
  for (int start = 0; start < items.length; start += size)
    items.sublist(
      start,
      start + size > items.length ? items.length : start + size,
    ),
];
