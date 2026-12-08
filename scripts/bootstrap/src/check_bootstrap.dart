// Varredura dos marcadores de adaptação em arquivos versionados e novos.
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'markers.dart';

class BootstrapReport {
  const BootstrapReport({required this.markers, required this.pending});

  final List<Marker> markers;

  /// `true` enquanto o checklist de adaptação existir.
  final bool pending;

  bool get ok => pending || markers.isEmpty;
}

List<String> _trackedAndUntracked(String root) {
  final ProcessResult result = Process.runSync(
    'git',
    <String>[
      '-c',
      'core.quotepath=false',
      'ls-files',
      '--cached',
      '--others',
      '--exclude-standard',
    ],
    workingDirectory: root,
    stdoutEncoding: utf8,
  );
  if (result.exitCode != 0) return <String>[];
  return (result.stdout as String)
      .split(RegExp(r'\r?\n'))
      .where((String line) => line.trim().isNotEmpty)
      .toList();
}

BootstrapReport checkBootstrap(String root) {
  final List<Marker> markers = <Marker>[];
  for (final String file in _trackedAndUntracked(root)) {
    if (!isMarkerCandidate(file)) continue;
    final File source = File(p.join(root, file));
    if (!source.existsSync()) continue;
    final String content;
    try {
      content = source.readAsStringSync();
    } on FileSystemException {
      continue;
    }
    markers.addAll(findMarkers(file, content));
  }
  return BootstrapReport(
    markers: markers,
    pending: File(p.join(root, bootstrapChecklist)).existsSync(),
  );
}

void printBootstrapReport(BootstrapReport report, {String indent = ''}) {
  if (report.markers.isEmpty) {
    stdout.writeln('${indent}Nenhum marcador TODO(bootstrap) restante.');
    return;
  }
  final IOSink sink = report.ok ? stdout : stderr;
  final String label = report.pending ? 'AVISO' : 'ERRO';
  for (final Marker marker in report.markers) {
    sink.writeln('$indent$label: $marker');
  }
  sink.writeln(
    report.pending
        ? '$indent${report.markers.length} marcador(es) de adaptação pendente(s) '
              '(ver $bootstrapChecklist).'
        : '$indent$bootstrapChecklist foi removido, mas restam '
              '${report.markers.length} marcador(es): adapte-os antes de seguir.',
  );
}
