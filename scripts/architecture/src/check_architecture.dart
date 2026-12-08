// Varredura de lib/ com as regras de rules.dart.
import 'dart:io';

import 'package:path/path.dart' as p;

import 'rules.dart';

/// Violações em todos os `.dart` de `lib/` sob [root].
List<ArchitectureViolation> checkArchitecture(String root) {
  final Directory lib = Directory(p.join(root, 'lib'));
  if (!lib.existsSync()) return <ArchitectureViolation>[];
  final List<ArchitectureViolation> violations = <ArchitectureViolation>[];
  final List<File> files =
      lib
          .listSync(recursive: true)
          .whereType<File>()
          .where((File file) => file.path.endsWith('.dart'))
          .toList()
        ..sort((File a, File b) => a.path.compareTo(b.path));
  for (final File file in files) {
    final String relative = p
        .relative(file.path, from: root)
        .replaceAll(r'\', '/');
    violations.addAll(checkFile(relative, file.readAsStringSync()));
  }
  return violations;
}
