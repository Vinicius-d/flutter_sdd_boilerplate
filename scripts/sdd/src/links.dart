// Verificação de links Markdown locais (inline e por referência), com
// fragmentos. Links externos são preservados sem consulta de rede.
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'diagnostic.dart';
import 'markdown.dart';

class _Link {
  const _Link(this.target, {this.reference});

  final String? target;
  final String? reference;
}

/// Âncoras no estilo do GitHub, com sufixo `-n` para títulos repetidos: tags
/// HTML e pontuação (inclusive Unicode, como `—`) somem; letras acentuadas,
/// dígitos, `-` e `_` permanecem; cada espaço vira `-`.
List<String> headings(String text) {
  final Map<String, int> counts = <String, int>{};
  final RegExp heading = RegExp(r'^\s{0,3}#{1,6}\s+(.+?)(?:\s+#+)?\s*$');
  final RegExp html = RegExp(r'<[^>]*>');
  final RegExp punctuation = RegExp(r'[^\p{L}\p{M}\p{N}\s_-]', unicode: true);
  final List<String> anchors = <String>[];
  for (final String line in text.split('\n')) {
    final String? title = heading.firstMatch(line)?.group(1);
    if (title == null) continue;
    final String slug = title
        .toLowerCase()
        .replaceAll(html, '')
        .replaceAll(punctuation, '')
        .replaceAll(RegExp(r'\s'), '-');
    final int count = counts[slug] ?? 0;
    counts[slug] = count + 1;
    anchors.add(count == 0 ? slug : '$slug-$count');
  }
  return anchors;
}

String _target(String value) {
  final String trimmed = value.trim();
  if (trimmed.startsWith('<')) {
    final int close = trimmed.indexOf('>');
    return close < 0 ? trimmed.substring(1) : trimmed.substring(1, close);
  }
  return trimmed.split(RegExp('\\s+["\']')).first;
}

/// Decodifica somente sequências `%XX` (UTF-8), preservando caracteres
/// não ASCII literais, como `#seção`, que o `Uri.decodeComponent` rejeita.
String _decode(String value) {
  if (RegExp(r'%(?![0-9A-Fa-f]{2})').hasMatch(value)) {
    throw ArgumentError.value(
      value,
      'value',
      'Codificação percentual inválida',
    );
  }
  return value.replaceAllMapped(
    RegExp(r'(?:%[0-9A-Fa-f]{2})+'),
    (Match match) => utf8.decode(<int>[
      for (int i = 0; i < match.group(0)!.length; i += 3)
        int.parse(match.group(0)!.substring(i + 1, i + 3), radix: 16),
    ]),
  );
}

String _normalize(String key) =>
    key.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();

List<_Link> _destinations(String text) {
  // Fences e código inline são exemplos, não links vivos.
  final String source = withoutFences(text)
      .replaceAll(RegExp(r'(`+)[^\n]*?\1'), '');
  final Map<String, String> references = <String, String>{};
  final List<_Link> links = <_Link>[];
  final RegExp definition = RegExp(
    r'^\s{0,3}\[([^\]]+)\]:\s*(.+)$',
    multiLine: true,
  );
  for (final RegExpMatch match in definition.allMatches(source)) {
    final String target = _target(match.group(2)!);
    references[_normalize(match.group(1)!)] = target;
    links.add(_Link(target));
  }
  final String prose = source.replaceAll(
    RegExp(r'^\s{0,3}\[[^\]]+\]:.*$', multiLine: true),
    '',
  );
  // Equilibra colchetes no texto e parênteses no destino.
  for (int index = 0; index < prose.length; index++) {
    if (prose[index] != '[' || (index > 0 && prose[index - 1] == r'\')) {
      continue;
    }
    int end = index + 1;
    int brackets = 1;
    while (end < prose.length && brackets > 0) {
      if (prose[end] == '[') brackets++;
      if (prose[end] == ']') brackets--;
      if (brackets > 0) end++;
    }
    if (brackets > 0) continue;
    final String label = prose.substring(index + 1, end);
    final String? next = end + 1 < prose.length ? prose[end + 1] : null;
    if (next == '(') {
      int cursor = end + 2;
      int balance = 1;
      while (cursor < prose.length && balance > 0) {
        if (prose[cursor - 1] != r'\') {
          if (prose[cursor] == '(') balance++;
          if (prose[cursor] == ')') balance--;
        }
        if (balance > 0) cursor++;
      }
      if (balance == 0) {
        links.add(_Link(_target(prose.substring(end + 2, cursor))));
        index = cursor;
      }
    } else if (next == '[') {
      final int close = prose.indexOf(']', end + 2);
      if (close >= 0) {
        final String raw = prose.substring(end + 2, close);
        final String key = _normalize(raw.isEmpty ? label : raw);
        links.add(_Link(references[key], reference: key));
        index = close;
      }
    } else if (references.containsKey(_normalize(label))) {
      links.add(_Link(references[_normalize(label)]));
      index = end;
    }
  }
  return links;
}

/// Arquivos `.md` sob [directory], recursivamente, ignorando symlinks.
List<String> markdownFiles(String directory) {
  final List<String> files = <String>[];
  final List<FileSystemEntity> entries = Directory(directory).listSync(
    followLinks: false,
  )..sort((FileSystemEntity a, FileSystemEntity b) => a.path.compareTo(b.path));
  for (final FileSystemEntity entry in entries) {
    if (entry is Link) continue;
    if (entry is Directory) {
      files.addAll(markdownFiles(entry.path));
    } else if (entry is File && p.extension(entry.path) == '.md') {
      files.add(entry.path);
    }
  }
  return files;
}

String? _realPath(String path) {
  switch (FileSystemEntity.typeSync(path)) {
    case FileSystemEntityType.notFound:
      return null;
    case FileSystemEntityType.directory:
      return Directory(path).resolveSymbolicLinksSync();
    default:
      return File(path).resolveSymbolicLinksSync();
  }
}

void checkLinks(String file, String root, DiagnosticSink sink) {
  final String? real = _realPath(file);
  if (real == null || !isWithin(root, real)) {
    sink.report(file, 'artifact', 'Documento governado escapa da raiz.');
    return;
  }
  final String text = File(file).readAsStringSync();
  final RegExp external = RegExp(
    r'^(?:[a-z][a-z0-9+.-]*:|//)',
    caseSensitive: false,
  );
  for (final _Link link in _destinations(text)) {
    void fail(String message) => sink.report(file, 'link', message);
    final String? target = link.target;
    if (target == null) {
      fail('Referência Markdown não definida: ${link.reference}.');
      continue;
    }
    if (external.hasMatch(target)) continue;
    final int hash = target.indexOf('#');
    final String location = hash < 0 ? target : target.substring(0, hash);
    final String? rawFragment = hash < 0 ? null : target.substring(hash + 1);
    String local;
    String? fragment;
    try {
      local = _decode(location.split('?').first)
          .replaceAllMapped(RegExp(r'\\([()])'), (Match m) => m.group(1)!);
      fragment = rawFragment == null ? null : _decode(rawFragment);
    } on ArgumentError {
      fail('URL local inválida: $target.');
      continue;
    } on FormatException {
      fail('URL local inválida: $target.');
      continue;
    }
    final String candidate = local.isEmpty
        ? file
        : local.startsWith('/')
        ? p.join(root, local.substring(1))
        : p.normalize(p.join(p.dirname(file), local));
    final String? actual = _realPath(candidate);
    if (actual == null) {
      fail('Destino local inexistente: $target.');
      continue;
    }
    if (!isWithin(root, actual)) {
      fail('Link escapa da raiz: $target.');
      continue;
    }
    if (fragment != null &&
        fragment.isNotEmpty &&
        p.extension(actual) == '.md' &&
        FileSystemEntity.isFileSync(actual)) {
      final String body = withoutFences(File(actual).readAsStringSync());
      final RegExp anchor = RegExp(
        '(?:id|name)=["\']${RegExp.escape(fragment)}["\']',
      );
      if (!headings(body).contains(fragment) && !anchor.hasMatch(body)) {
        fail('Fragmento inexistente: $target.');
      }
    }
  }
}
