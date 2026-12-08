// Utilitários de Markdown compartilhados pelo checker SDD. Somente leitura.
import 'package:path/path.dart' as p;

final RegExp _placeholder = RegExp(
  r'\b(?:TODO|TBD)\b|<[^>]+>|AAAA-MM-DD|YYYY-MM-DD',
  caseSensitive: false,
);

/// Verdadeiro quando o valor é texto não vazio e sem marcador de template.
bool substantive(String? value) =>
    value != null && value.trim().isNotEmpty && !_placeholder.hasMatch(value);

/// Verdadeiro para escalares textuais obrigatórios do frontmatter.
bool isText(Object? value) => value is String && substantive(value);

/// Data `YYYY-MM-DD` válida no calendário (inclusive anos bissextos).
bool isDate(Object? value) {
  if (value is! String || !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) {
    return false;
  }
  final List<int> parts = value.split('-').map(int.parse).toList();
  final DateTime date = DateTime.utc(parts[0], parts[1], parts[2]);
  return date.year == parts[0] &&
      date.month == parts[1] &&
      date.day == parts[2];
}

/// `child` está dentro de `root` (ou é a própria raiz).
bool isWithin(String root, String child) =>
    p.equals(root, child) || p.isWithin(root, child);

/// Remove o conteúdo de code fences: exemplos não são declarações vivas.
String withoutFences(String text) {
  String? fence;
  final RegExp mark = RegExp(r'^\s{0,3}(`{3,}|~{3,})');
  return text
      .split('\n')
      .map((String line) {
        final String? opening = mark.firstMatch(line)?.group(1);
        if (opening != null && fence == null) {
          fence = opening;
          return '';
        }
        if (fence != null) {
          if (opening != null &&
              opening[0] == fence![0] &&
              opening.length >= fence!.length) {
            fence = null;
          }
          return '';
        }
        return line;
      })
      .join('\n');
}

String clean(String value) =>
    value.replaceAll('**', '').replaceAll('`', '').trim();

/// Corpo da seção `##` cujo título casa com [heading], até a próxima `##`.
String section(String text, RegExp heading) {
  final List<String> lines = withoutFences(text).split('\n');
  final RegExp level2 = RegExp(r'^##\s+');
  final int start = lines.indexWhere(
    (String line) => level2.hasMatch(line) && heading.hasMatch(line),
  );
  if (start < 0) return '';
  int end = lines.length;
  for (int index = start + 1; index < lines.length; index++) {
    if (level2.hasMatch(lines[index])) {
      end = index;
      break;
    }
  }
  return lines.sublist(start + 1, end).join('\n').trim();
}

/// Valor do campo `- **Nome:** valor`, incluindo linhas de continuação.
/// [name] é uma expressão regular (permite alternativas).
String field(String text, String name) {
  final List<String> lines = clean(text).split('\n');
  final RegExp pattern = RegExp(
    '^\\s*(?:-\\s*)?(?:$name):\\s*(.*)\$',
    caseSensitive: false,
  );
  final int start = lines.indexWhere(pattern.hasMatch);
  if (start < 0) return '';
  final List<String> parts = <String>[
    pattern.firstMatch(lines[start])!.group(1)!,
  ];
  final RegExp nextField = RegExp(r'^\s*-\s*[^:]+:|^##');
  for (int index = start + 1; index < lines.length; index++) {
    if (nextField.hasMatch(lines[index])) break;
    parts.add(lines[index]);
  }
  return parts.join('\n').trim();
}

/// Campo `Data` com uma data real.
bool dateField(String text) => isDate(
  RegExp(r'\d{4}-\d{2}-\d{2}').firstMatch(field(text, 'Data'))?.group(0),
);
