// Regras de arquitetura do CLAUDE.md verificadas por análise de texto, sem
// I/O (testadas em test/scripts/architecture/rules_test.dart).

/// Únicos arquivos onde o service locator pode ser usado (composition roots).
const Set<String> compositionRoots = <String>{
  'lib/core/di/service_locator.dart',
  'lib/core/routes/app_router.dart',
  // Inicialização do app (handlers globais de erro).
  'lib/bootstrap.dart',
};

/// Código gerado fica fora das regras.
const List<String> generatedPrefixes = <String>[
  'lib/generated/',
  'lib/core/api/generated/',
];

class ArchitectureViolation {
  const ArchitectureViolation(this.file, this.line, this.rule, this.message);

  final String file;
  final int line;
  final String rule;
  final String message;

  @override
  String toString() => '$file:$line [$rule] $message';
}

final RegExp _serviceLocator = RegExp(
  r'(?<![\w.])sl\s*(<[^>]*>)?\s*\(|\bGetIt\.(instance|I)\b',
);
final RegExp _import = RegExp(r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''');

/// Imports proibidos na camada de domínio: o domínio é Dart puro e não
/// conhece UI, transporte nem as outras camadas.
const List<String> _domainForbidden = <String>[
  'package:flutter/',
  'package:material_ui/',
  'package:cupertino_ui/',
  'package:flutter_bloc/',
  'package:dio/',
  'package:retrofit/',
  '/core/api/',
];

bool _inLayer(String file, String layer) => file.contains('/$layer/');

bool _importsLayer(String uri, String layer) =>
    uri.contains('/$layer/') || uri.startsWith('$layer/');

/// Violações de [content] (arquivo [file], caminho relativo à raiz com `/`).
List<ArchitectureViolation> checkFile(String file, String content) {
  if (!file.startsWith('lib/') || !file.endsWith('.dart')) {
    return <ArchitectureViolation>[];
  }
  if (generatedPrefixes.any(file.startsWith)) return <ArchitectureViolation>[];

  final List<ArchitectureViolation> violations = <ArchitectureViolation>[];
  final List<String> lines = content.split(RegExp(r'\r?\n'));
  for (int index = 0; index < lines.length; index++) {
    final String line = lines[index];
    final String code = line.split('//').first;
    void report(String rule, String message) =>
        violations.add(ArchitectureViolation(file, index + 1, rule, message));

    if (!compositionRoots.contains(file) && _serviceLocator.hasMatch(code)) {
      report(
        'service-locator',
        'sl()/GetIt só nos composition roots (service_locator.dart, app_router.dart, bootstrap.dart); '
            'receba a dependência por construtor.',
      );
    }

    final RegExpMatch? match = _import.firstMatch(line);
    if (match == null) continue;
    final String uri = match.group(1)!;

    if (uri.startsWith('package:get/')) {
      report(
        'getx',
        'GetX foi removido do padrão do projeto; use BLoC e get_it.',
      );
    }
    if (_inLayer(file, 'domain')) {
      if (_domainForbidden.any(uri.contains)) {
        report(
          'layer-domain',
          'Domínio é Dart puro: não importe UI, Bloc, transporte ou client gerado ($uri).',
        );
      }
      if (_importsLayer(uri, 'data') || _importsLayer(uri, 'presentation')) {
        report(
          'layer-domain',
          'Domínio não depende de data/ nem de presentation/ ($uri).',
        );
      }
    }
    if (_inLayer(file, 'presentation')) {
      if (_importsLayer(uri, 'data') || uri.contains('/core/api/')) {
        report(
          'layer-presentation',
          'Apresentação não acessa data sources, repositórios concretos nem a API ($uri); use um use case.',
        );
      }
    }
    if (_inLayer(file, 'data') && _importsLayer(uri, 'presentation')) {
      report('layer-data', 'Dados não dependem de presentation/ ($uri).');
    }
  }
  return violations;
}
