// Normaliza o OpenAPI exportado pelo backend para o contrato do app.
// Funções puras: recebem e devolvem mapas JSON, sem I/O.
import 'dart:convert';

/// Esquemas de segurança de rotas que o app nunca chama (por exemplo, rotas
/// servidor a servidor); o snapshot do app não as inclui.
/// TODO(bootstrap): ajuste aos esquemas declarados pelo backend do app.
const Set<String> excludedSecuritySchemes = <String>{'server-to-server'};

/// Esquema de segurança das rotas autenticadas pelo usuário do app.
/// TODO(bootstrap): ajuste ao nome do esquema declarado pelo backend.
const String accessTokenScheme = 'access-token';

const String _schemaRefPrefix = '#/components/schemas/';

/// `SymptomCategoryController_findPaged` → `SymptomCategoryFindPaged`.
String pascal(String value) => value
    .replaceAll('Controller', '')
    .split(RegExp(r'[^A-Za-z0-9]+'))
    .where((String part) => part.isNotEmpty)
    .map((String part) => part[0].toUpperCase() + part.substring(1))
    .join();

Map<String, dynamic> _copy(Map<String, dynamic> value) =>
    jsonDecode(jsonEncode(value)) as Map<String, dynamic>;

Map<String, dynamic> _map(Object? value) =>
    (value as Map<String, dynamic>?) ?? <String, dynamic>{};

List<dynamic> _securityOf(Map<String, dynamic> operation, Object? fallback) =>
    (operation['security'] ?? fallback ?? <dynamic>[]) as List<dynamic>;

bool _requires(List<dynamic> security, String scheme) => security.any(
  (dynamic entry) => (entry as Map<String, dynamic>).containsKey(scheme),
);

bool _excluded(List<dynamic> security) =>
    excludedSecuritySchemes.any((String scheme) => _requires(security, scheme));

Iterable<MapEntry<String, Map<String, dynamic>>> _operations(
  Map<String, dynamic> pathItem,
) sync* {
  for (final MapEntry<String, dynamic> entry in pathItem.entries) {
    if (entry.value is Map<String, dynamic> &&
        (entry.value as Map<String, dynamic>).containsKey('responses')) {
      yield MapEntry<String, Map<String, dynamic>>(
        entry.key,
        entry.value as Map<String, dynamic>,
      );
    }
  }
}

void _collectRefs(Object? node, Set<String> out) {
  if (node is Map) {
    final Object? ref = node[r'$ref'];
    if (ref is String && ref.startsWith(_schemaRefPrefix)) {
      out.add(ref.substring(_schemaRefPrefix.length));
    }
    for (final Object? value in node.values) {
      _collectRefs(value, out);
    }
  } else if (node is List) {
    for (final Object? value in node) {
      _collectRefs(value, out);
    }
  }
}

/// Número de ocorrências de `allOf` (o snapshot normalizado deve ter zero).
int countAllOf(Object? node) {
  if (node is Map) {
    return (node.containsKey('allOf') ? 1 : 0) +
        node.values.fold(0, (int sum, Object? v) => sum + countAllOf(v));
  }
  if (node is List) {
    return node.fold(0, (int sum, Object? v) => sum + countAllOf(v));
  }
  return 0;
}

/// Remove as operações de [excludedSecuritySchemes], os schemas e tags que só elas usam,
/// e achata `allOf` em schemas nomeados. Não altera [spec].
Map<String, dynamic> normalizeForApp(Map<String, dynamic> spec) {
  final Map<String, dynamic> out = _copy(spec);
  final Object? globalSecurity = out['security'];

  final Map<String, dynamic> paths = <String, dynamic>{};
  _map(out['paths']).forEach((String path, dynamic item) {
    final Map<String, dynamic> pathItem = item as Map<String, dynamic>;
    final Map<String, dynamic> kept = <String, dynamic>{};
    pathItem.forEach((String key, dynamic value) {
      final bool isOperation =
          value is Map<String, dynamic> && value.containsKey('responses');
      if (!isOperation) {
        kept[key] = value;
      } else if (!_excluded(_securityOf(value, globalSecurity))) {
        kept[key] = value;
      }
    });
    if (_operations(kept).isNotEmpty) paths[path] = kept;
  });
  out['paths'] = paths;

  final Map<String, dynamic> components = _map(out['components']);
  // Achata antes de podar: um schema usado só como parte de `allOf` fica sem
  // referência depois do achatamento e precisa sair do snapshot, senão uma
  // nova normalização mudaria o arquivo.
  _Flattener(_map(components['schemas'])).flatten(paths);
  _stringifyEnums(out);

  final Map<String, dynamic> schemas = _map(components['schemas']);
  final Set<String> reachable = <String>{};
  _collectRefs(paths, reachable);
  final List<String> pending = reachable.toList();
  while (pending.isNotEmpty) {
    final Set<String> nested = <String>{};
    _collectRefs(schemas[pending.removeLast()], nested);
    for (final String name in nested) {
      if (reachable.add(name)) pending.add(name);
    }
  }
  components['schemas'] = <String, dynamic>{
    for (final MapEntry<String, dynamic> entry in schemas.entries)
      if (reachable.contains(entry.key)) entry.key: entry.value,
  };
  final Map<String, dynamic> schemes = _map(components['securitySchemes'])
    ..removeWhere(
      (String key, dynamic _) => excludedSecuritySchemes.contains(key),
    );
  components['securitySchemes'] = schemes;
  out['components'] = components;

  final Set<String> usedTags = <String>{
    for (final dynamic item in paths.values)
      for (final MapEntry<String, Map<String, dynamic>> op in _operations(
        item as Map<String, dynamic>,
      ))
        ...((op.value['tags'] as List<dynamic>?) ?? <dynamic>[]).cast<String>(),
  };
  if (out['tags'] is List) {
    out['tags'] = (out['tags'] as List<dynamic>)
        .where(
          (dynamic tag) =>
              usedTags.contains((tag as Map<String, dynamic>)['name']),
        )
        .toList();
  }
  return out;
}

/// Troca enums de string por `String`, com os valores permitidos na
/// descrição: um valor novo do backend chega cru ao app já instalado, em vez
/// de virar `$unknown` sem o texto original.
void _stringifyEnums(Object? node) {
  if (node is List) {
    node.forEach(_stringifyEnums);
    return;
  }
  if (node is! Map<String, dynamic>) return;
  final Object? values = node['enum'];
  if (node['type'] == 'string' && values is List) {
    node
      ..remove('enum')
      ..['description'] = _describe(
        node['description'],
        'Valores: ${values.join(', ')}.',
      );
  }
  // `format: date` vira DateTime no gerador, que o serializa com hora
  // (`2026-10-22T00:00:00.000`) e pode deslocar o dia pelo fuso. Como String,
  // o dia civil vai e volta exatamente como o app já enviava e lia.
  if (node['type'] == 'string' && node['format'] == 'date') {
    node
      ..remove('format')
      ..['description'] = _describe(
        node['description'],
        'Formato: YYYY-MM-DD.',
      );
  }
  node.values.forEach(_stringifyEnums);
}

String _describe(Object? description, String suffix) {
  final String text = (description as String? ?? '').trim();
  return text.isEmpty
      ? suffix
      : '${text.replaceFirst(RegExp(r'\.$'), '')}. $suffix';
}

/// Achata `allOf` em schemas de objeto concretos. Os nomes vêm do contexto:
/// `<OperationId>Response`, `<...>Payload` para a propriedade `response` do
/// envelope, `<...>Item` para itens de lista.
class _Flattener {
  _Flattener(this.schemas);

  final Map<String, dynamic> schemas;

  Map<String, dynamic> _resolve(Map<String, dynamic> node) {
    final Object? ref = node[r'$ref'];
    if (ref is String) {
      final Map<String, dynamic> target = _map(
        schemas[ref.substring(_schemaRefPrefix.length)],
      );
      return target.containsKey('allOf') ? _merge(target) : target;
    }
    return node.containsKey('allOf') ? _merge(node) : node;
  }

  Map<String, dynamic> _merge(Map<String, dynamic> node) {
    final Map<String, dynamic> properties = <String, dynamic>{};
    final List<String> required = <String>[];
    for (final dynamic part in node['allOf'] as List<dynamic>) {
      final Map<String, dynamic> resolved = _resolve(
        part as Map<String, dynamic>,
      );
      properties.addAll(_map(resolved['properties']));
      for (final dynamic name
          in (resolved['required'] as List<dynamic>?) ?? <dynamic>[]) {
        if (!required.contains(name)) required.add(name as String);
      }
    }
    return <String, dynamic>{
      'type': 'object',
      if (node['description'] != null) 'description': node['description'],
      'properties': properties,
      if (required.isNotEmpty) 'required': required,
    };
  }

  /// `$ref` da única parte de um `allOf` quando ela aponta para um schema que
  /// não é objeto (enum, string, número); `null` nos demais casos.
  String? _scalarRef(List<dynamic> parts) {
    if (parts.length != 1) return null;
    final Object? ref = _map(parts.single)[r'$ref'];
    if (ref is! String) return null;
    final Map<String, dynamic> target = _map(
      schemas[ref.substring(_schemaRefPrefix.length)],
    );
    final bool isObject =
        target['type'] == 'object' ||
        target.containsKey('properties') ||
        target.containsKey('allOf');
    return isObject ? null : ref;
  }

  String _register(String hint, Map<String, dynamic> schema) {
    String name = hint;
    int suffix = 2;
    while (schemas.containsKey(name)) {
      name = '$hint$suffix';
      suffix++;
    }
    schemas[name] = schema;
    return name;
  }

  String _propertyHint(String hint, String property) =>
      '$hint${property == 'response' ? 'Payload' : pascal(property)}';

  Object? _visit(Object? node, String hint) {
    if (node is List) {
      return node.map((Object? item) => _visit(item, hint)).toList();
    }
    if (node is! Map<String, dynamic> || node.containsKey(r'$ref')) {
      return node;
    }
    if (node.containsKey('allOf')) {
      // `@ApiProperty({ enum: X, enumName, nullable: true })` vira
      // `{nullable, allOf: [X]}` com X um enum de string: não há o que
      // mesclar, e o merge o trocaria por um objeto vazio que recusa a string.
      final String? scalar = _scalarRef(node['allOf'] as List<dynamic>);
      if (scalar != null) {
        return <String, dynamic>{
          r'$ref': scalar,
          if (node['description'] != null) 'description': node['description'],
          if (node['nullable'] == true) 'nullable': true,
        };
      }
      final Map<String, dynamic> merged = _merge(node);
      final Map<String, dynamic> properties = _map(merged['properties']);
      for (final String key in properties.keys.toList()) {
        properties[key] = _visit(properties[key], _propertyHint(hint, key));
      }
      return <String, dynamic>{
        r'$ref': '$_schemaRefPrefix${_register(hint, merged)}',
        // `@ApiProperty({ type: () => X, nullable: true })` vira
        // `{nullable, allOf: [X]}`: sem o nullable, uma propriedade
        // obrigatória que o backend envia como null quebraria o model gerado.
        if (node['nullable'] == true) 'nullable': true,
      };
    }
    return <String, dynamic>{
      for (final MapEntry<String, dynamic> entry in node.entries)
        entry.key: switch (entry.key) {
          'properties' when entry.value is Map<String, dynamic> =>
            <String, dynamic>{
              for (final MapEntry<String, dynamic> property
                  in (entry.value as Map<String, dynamic>).entries)
                property.key: _visit(
                  property.value,
                  _propertyHint(hint, property.key),
                ),
            },
          'items' => _visit(entry.value, '${hint}Item'),
          _ => entry.value,
        },
    };
  }

  void flatten(Map<String, dynamic> paths) {
    for (final String name in schemas.keys.toList()) {
      final Map<String, dynamic> schema = _map(schemas[name]);
      final Map<String, dynamic> flat = schema.containsKey('allOf')
          ? _merge(schema)
          : schema;
      final Map<String, dynamic> properties = _map(flat['properties']);
      for (final String key in properties.keys.toList()) {
        properties[key] = _visit(properties[key], '$name${pascal(key)}');
      }
      schemas[name] = flat;
    }
    for (final dynamic item in paths.values) {
      for (final MapEntry<String, Map<String, dynamic>> op in _operations(
        item as Map<String, dynamic>,
      )) {
        final String base = pascal(op.value['operationId'] as String);
        _visitContent(_map(op.value['responses']).values, '${base}Response');
        final Object? body = op.value['requestBody'];
        if (body != null) _visitContent(<Object?>[body], '${base}Body');
      }
    }
  }

  void _visitContent(Iterable<Object?> holders, String hint) {
    for (final Object? holder in holders) {
      for (final dynamic media in _map(_map(holder)['content']).values) {
        final Map<String, dynamic> m = media as Map<String, dynamic>;
        if (m['schema'] != null) m['schema'] = _visit(m['schema'], hint);
      }
    }
  }
}

/// Operação que exige o token da usuária (`access-token`).
class SecuredOperation {
  const SecuredOperation(this.method, this.path);

  /// Método HTTP em maiúsculas.
  final String method;

  /// Caminho com parâmetros, como `/api/article/{id}`.
  final String path;

  /// Expressão que casa o caminho já resolvido (`/api/article/42`).
  String get pattern =>
      '^${path.split(RegExp(r'\{[^}]+\}')).map(RegExp.escape).join('[^/]+')}\$';
}

/// Operações que exigem `access-token`, na ordem do snapshot.
List<SecuredOperation> securedOperations(
  Map<String, dynamic> spec,
) => <SecuredOperation>[
  for (final MapEntry<String, dynamic> path in _map(spec['paths']).entries)
    for (final MapEntry<String, Map<String, dynamic>> op in _operations(
      path.value as Map<String, dynamic>,
    ))
      if (_requires(_securityOf(op.value, spec['security']), accessTokenScheme))
        SecuredOperation(op.key.toUpperCase(), path.key),
];
