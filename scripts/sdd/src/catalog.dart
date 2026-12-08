// Checker estrutural do catálogo `specs/`. Somente leitura: não escreve
// arquivos, não executa Git e não muda estados.
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

import 'diagnostic.dart';
import 'links.dart';
import 'markdown.dart';
import 'state.dart';

const String constitutionPath =
    'docs/development-strategies/sdd/constitution.md';
const String guidesPath = 'docs/development-strategies/sdd';

const List<String> _requiredText = <String>[
  'id',
  'title',
  'slug',
  'strategy',
  'domain',
  'capability',
  'objective',
  'summary',
  'constitution_version',
];

const List<String> _requiredLists = <String>[
  'owners',
  'reviewers',
  'aliases',
  'code_paths',
  'related_specs',
  'supersedes',
];

final RegExp _identity = RegExp(
  r'^\d{4}-\d{2}-\d{2}-[a-z0-9]+(?:-[a-z0-9]+){2,}$',
);
final RegExp _frontmatter = RegExp(r'^---\r?\n([\s\S]*?)\r?\n---(?:\r?\n|$)');

String? _constitutionVersion(String root, DiagnosticSink sink) {
  final File file = File(p.join(root, constitutionPath));
  if (!file.existsSync()) {
    sink.report(
      file.path,
      'constitution',
      'Constituição vigente não encontrada.',
    );
    return null;
  }
  final String? version = RegExp(r'(?:\*\*)?Versão:(?:\*\*)?\s*(\d+\.\d+\.\d+)')
      .firstMatch(file.readAsStringSync())
      ?.group(1);
  if (version == null) {
    sink.report(
      file.path,
      'constitution',
      'Versão constitucional não identificada.',
    );
  }
  return version;
}

SpecEntry? _readSpec(
  Directory directory,
  String? version,
  DiagnosticSink sink,
) {
  final String name = p.basename(directory.path);
  final String file = p.join(directory.path, 'spec.md');
  if (FileSystemEntity.isLinkSync(file)) {
    sink.report(file, 'artifact', 'spec.md não pode ser symlink.');
    return null;
  }
  if (!FileSystemEntity.isFileSync(file)) {
    sink.report(file, 'artifact', 'spec.md obrigatório não encontrado.');
    return null;
  }
  final String source = File(file).readAsStringSync().replaceFirst('﻿', '');
  final RegExpMatch? match = _frontmatter.firstMatch(source);
  if (match == null) {
    sink.report(file, 'frontmatter', 'Frontmatter YAML obrigatório ausente.');
    return null;
  }
  final Object? parsed;
  try {
    parsed = loadYaml(match.group(1)!);
  } on YamlException catch (cause) {
    sink.report(
      file,
      'frontmatter',
      'Frontmatter YAML inválido: ${cause.message}',
    );
    return null;
  }
  if (parsed is! Map) {
    sink.report(file, 'frontmatter', 'Frontmatter deve ser um mapa YAML.');
    return null;
  }
  final Map<dynamic, dynamic> data = parsed;
  final String body = withoutFences(source.substring(match.end));

  if (!_identity.hasMatch(name) ||
      data['id'] != name ||
      data['id'] != '${data['created_at']}-${data['slug']}' ||
      !isDate(data['created_at'])) {
    sink.report(
      file,
      'identity',
      'Pasta, id, data real de criação e slug devem definir a mesma identidade completa.',
    );
  }
  for (final String key in _requiredText) {
    if (!isText(data[key])) {
      sink.report(
        file,
        'metadata',
        'Campo $key obrigatório, textual e sem placeholder.',
      );
    }
  }
  for (final String key in _requiredLists) {
    final Object? value = data[key];
    final bool valid =
        value is List &&
        value.every(isText) &&
        (key != 'owners' || value.isNotEmpty);
    if (!valid) {
      sink.report(
        file,
        'metadata',
        'Campo $key deve ser lista de textos${key == 'owners' ? ' não vazia' : ''}.',
      );
    }
  }
  if (data['branch'] != null && !isText(data['branch'])) {
    sink.report(file, 'metadata', 'branch deve ser texto ou null.');
  }
  final Object? status = data['status'];
  if (data['strategy'] != 'sdd' ||
      status is! String ||
      !<String>[...progressionStates, ...terminalStates].contains(status)) {
    sink.report(file, 'metadata', 'Estratégia ou estado inválido.');
    return null;
  }
  final Object? updated = data['updated_at'];
  if (!isDate(updated) ||
      !isDate(data['created_at']) ||
      (updated! as String).compareTo(data['created_at'] as String) < 0) {
    sink.report(
      file,
      'metadata',
      'updated_at deve ser data real igual ou posterior à criação.',
    );
  }
  if (version != null && data['constitution_version'] != version) {
    final String adoption = section(body, RegExp('Adoção constitucional'));
    final bool approved =
        field(adoption, 'Status') == 'aprovado' &&
        <String>[
          'Aprovador',
          'Referência',
          'Justificativa',
        ].every((String key) => substantive(field(adoption, key))) &&
        dateField(adoption);
    if (field(adoption, 'Versão preservada') != data['constitution_version'] ||
        !approved) {
      sink.report(
        file,
        'metadata',
        'Versão diferente da vigente exige registro aprovado de adoção constitucional e justificativa.',
      );
    }
  }
  return SpecEntry(
    directory: directory.path,
    file: file,
    data: data,
    body: body,
  );
}

/// Verifica catálogo, estados, gates, cobertura e links a partir de [inputRoot].
/// [extraFiles] são documentos adicionais (relativos à raiz) cujos links locais
/// também são verificados.
List<SddDiagnostic> checkCatalog(
  String inputRoot, {
  List<String> extraFiles = const <String>[],
}) {
  final String root = Directory(inputRoot).resolveSymbolicLinksSync();
  final DiagnosticSink sink = DiagnosticSink(root);
  final String? version = _constitutionVersion(root, sink);

  final String specsPath = p.join(root, 'specs');
  if (FileSystemEntity.isLinkSync(specsPath)) {
    sink.report(specsPath, 'catalog', 'O catálogo não pode ser symlink.');
    return sink.sorted();
  }
  if (!FileSystemEntity.isDirectorySync(specsPath)) {
    sink.report(specsPath, 'catalog', 'Catálogo de specs não encontrado.');
    return sink.sorted();
  }

  final List<SpecEntry> catalog = <SpecEntry>[];
  final List<FileSystemEntity> entries = Directory(specsPath).listSync(
    followLinks: false,
  )..sort((FileSystemEntity a, FileSystemEntity b) => a.path.compareTo(b.path));
  for (final FileSystemEntity entry in entries) {
    if (entry is Link) {
      sink.report(
        entry.path,
        'catalog',
        'Diretórios de spec não podem ser symlinks.',
      );
      continue;
    }
    if (entry is! Directory) continue;
    final SpecEntry? spec = _readSpec(entry, version, sink);
    if (spec != null) catalog.add(spec);
  }

  final Set<String> ids = <String>{};
  for (final SpecEntry spec in catalog) {
    final String id = spec.data['id'].toString();
    if (!ids.add(id)) {
      sink.report(spec.file, 'duplicate-id', 'Identidade completa duplicada.');
    }
  }
  for (final SpecEntry spec in catalog) {
    for (final String key in <String>['related_specs', 'supersedes']) {
      final Object? relations = spec.data[key];
      if (relations is! List) continue;
      for (final Object? id in relations) {
        if (!ids.contains(id)) {
          sink.report(
            spec.file,
            'relation',
            'Destino de $key inexistente: $id.',
          );
        }
      }
    }
  }

  for (final SpecEntry spec in catalog) {
    checkState(spec, sink);
    for (final String file in markdownFiles(spec.directory)) {
      checkLinks(file, root, sink);
    }
  }

  final String guides = p.join(root, guidesPath);
  if (FileSystemEntity.isDirectorySync(guides)) {
    for (final String file in markdownFiles(guides)) {
      // Templates contêm placeholders e links ilustrativos intencionais.
      if (p.split(p.relative(file, from: root)).contains('templates')) continue;
      checkLinks(file, root, sink);
    }
  }
  final String catalogReadme = p.join(specsPath, 'README.md');
  if (FileSystemEntity.isFileSync(catalogReadme)) {
    checkLinks(catalogReadme, root, sink);
  }

  for (final String name in extraFiles) {
    final String file = p.normalize(p.join(root, name));
    if (!isWithin(root, file)) {
      sink.report(file, 'artifact', 'Documento extra escapa da raiz.');
      continue;
    }
    if (FileSystemEntity.isLinkSync(file)) {
      sink.report(
        file,
        'artifact',
        'Documento governado não pode ser symlink.',
      );
      continue;
    }
    if (!FileSystemEntity.isFileSync(file)) {
      sink.report(file, 'artifact', 'Documento extra não encontrado.');
      continue;
    }
    checkLinks(file, root, sink);
  }
  return sink.sorted();
}
