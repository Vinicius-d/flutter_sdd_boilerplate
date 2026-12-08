import 'package:path/path.dart' as p;

/// Violação encontrada pelo checker: arquivo relativo à raiz, regra e motivo.
class SddDiagnostic implements Comparable<SddDiagnostic> {
  const SddDiagnostic(this.file, this.rule, this.message);

  final String file;
  final String rule;
  final String message;

  @override
  int compareTo(SddDiagnostic other) {
    final int byFile = file.compareTo(other.file);
    return byFile != 0 ? byFile : rule.compareTo(other.rule);
  }

  @override
  String toString() => '$file [$rule]: $message';
}

/// Coleta diagnósticos com caminhos relativos à raiz e separador `/`.
class DiagnosticSink {
  DiagnosticSink(this.root);

  final String root;
  final List<SddDiagnostic> _items = <SddDiagnostic>[];

  void report(String file, String rule, String message) {
    final String relative = p.relative(file, from: root).replaceAll(r'\', '/');
    _items.add(SddDiagnostic(relative, rule, message));
  }

  List<SddDiagnostic> sorted() => <SddDiagnostic>[..._items]..sort();
}
