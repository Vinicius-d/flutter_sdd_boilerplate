// Marcadores de adaptação do boilerplate, sem I/O (testado em
// test/scripts/bootstrap/markers_test.dart).

/// Checklist de adaptação. Enquanto ele existir, os marcadores são só
/// avisos; depois de concluída a adaptação (arquivo removido), qualquer
/// marcador restante reprova o gate.
const String bootstrapChecklist = 'BOOTSTRAP.md';

/// Marcador no código e na configuração: `TODO(bootstrap): <o que adaptar>`.
final RegExp markerPattern = RegExp(r'TODO\(bootstrap\):\s*\S');

/// Arquivos que descrevem o mecanismo e não são marcadores reais.
const List<String> markerExemptPrefixes = <String>[
  'scripts/bootstrap/',
  'test/scripts/bootstrap/',
  bootstrapChecklist,
];

const List<String> _textExtensions = <String>[
  '.dart',
  '.yaml',
  '.yml',
  '.kts',
  '.gradle',
  '.xml',
  '.plist',
  '.pbxproj',
  '.json',
  '.md',
  '.csv',
  '.swift',
  '.kt',
  '.properties',
];

bool isMarkerCandidate(String file) =>
    !markerExemptPrefixes.any(file.startsWith) &&
    _textExtensions.any(file.endsWith);

class Marker {
  const Marker(this.file, this.line, this.text);

  final String file;
  final int line;
  final String text;

  @override
  String toString() => '$file:$line ${text.trim()}';
}

List<Marker> findMarkers(String file, String content) {
  final List<Marker> markers = <Marker>[];
  final List<String> lines = content.split(RegExp(r'\r?\n'));
  for (int index = 0; index < lines.length; index++) {
    if (markerPattern.hasMatch(lines[index])) {
      markers.add(Marker(file, index + 1, lines[index]));
    }
  }
  return markers;
}
