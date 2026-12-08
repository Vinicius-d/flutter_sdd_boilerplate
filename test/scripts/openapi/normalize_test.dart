import 'package:flutter_test/flutter_test.dart';

import '../../../scripts/openapi/src/normalize.dart';

Map<String, dynamic> _ref(String name) => <String, dynamic>{
  r'$ref': '#/components/schemas/$name',
};

Map<String, dynamic> _op(
  String id,
  String security, {
  Map<String, dynamic>? schema,
}) => <String, dynamic>{
  'operationId': id,
  'tags': <String>[id.split('_').first],
  'security': <Map<String, dynamic>>[
    <String, dynamic>{security: <String>[]},
  ],
  'responses': <String, dynamic>{
    '200': <String, dynamic>{
      'description': '',
      'content': <String, dynamic>{
        'application/json': <String, dynamic>{
          'schema': schema ?? _ref('BaseResponse'),
        },
      },
    },
  },
};

/// Contrato mínimo com o formato real do backend: envelope `BaseResponse`
/// composto por `allOf` com paginação e `data`.
Map<String, dynamic> _spec() => <String, dynamic>{
  'openapi': '3.0.0',
  'info': <String, dynamic>{'title': 'API', 'version': '2.0'},
  'tags': <Map<String, dynamic>>[
    <String, dynamic>{'name': 'SymptomCategoryController'},
    <String, dynamic>{'name': 'CmsController'},
  ],
  'paths': <String, dynamic>{
    '/api/symptom-category/find-paged': <String, dynamic>{
      'get': _op(
        'SymptomCategoryController_findPaged',
        'access-token',
        schema: <String, dynamic>{
          'allOf': <dynamic>[
            _ref('BaseResponse'),
            <String, dynamic>{
              'properties': <String, dynamic>{
                'response': <String, dynamic>{
                  'allOf': <dynamic>[
                    _ref('PaginatedResponseDTO'),
                    <String, dynamic>{
                      'properties': <String, dynamic>{
                        'data': <String, dynamic>{
                          'type': 'array',
                          'items': _ref('SymptomCategoryResponseDTO'),
                        },
                      },
                    },
                  ],
                },
              },
            },
          ],
        },
      ),
    },
    '/api/internal/users': <String, dynamic>{
      'get': _op(
        'CmsController_users',
        'server-to-server',
        schema: _ref('CmsOnlyDTO'),
      ),
    },
    '/api/auth/login': <String, dynamic>{
      'post': <String, dynamic>{
        ..._op('AuthController_login', 'access-token'),
        'security': <dynamic>[],
        'requestBody': <String, dynamic>{
          'content': <String, dynamic>{
            'application/json': <String, dynamic>{'schema': _ref('LoginDTO')},
          },
        },
      },
    },
  },
  'components': <String, dynamic>{
    'securitySchemes': <String, dynamic>{
      'access-token': <String, dynamic>{'type': 'http'},
      'server-to-server': <String, dynamic>{'type': 'http'},
    },
    'schemas': <String, dynamic>{
      'BaseResponse': <String, dynamic>{
        'type': 'object',
        'required': <String>['success'],
        'properties': <String, dynamic>{
          'success': <String, dynamic>{'type': 'boolean'},
        },
      },
      'PaginatedResponseDTO': <String, dynamic>{
        'type': 'object',
        'required': <String>['total'],
        'properties': <String, dynamic>{
          'total': <String, dynamic>{'type': 'number'},
        },
      },
      'SymptomCategoryResponseDTO': <String, dynamic>{
        'type': 'object',
        'required': <String>['parent'],
        'properties': <String, dynamic>{
          'name': <String, dynamic>{'type': 'string'},
          'height': <String, dynamic>{'type': 'number', 'nullable': true},
          // Formato do Nest para `@ApiProperty({ type: () => X, nullable: true })`.
          'parent': <String, dynamic>{
            'nullable': true,
            'type': 'object',
            'allOf': <dynamic>[_ref('PaginatedResponseDTO')],
          },
          // `@ApiProperty({ enum: X, enumName, nullable: true })`.
          'step': <String, dynamic>{
            'description': 'Último step',
            'nullable': true,
            'allOf': <dynamic>[_ref('StepEnum')],
          },
        },
      },
      'StepEnum': <String, dynamic>{
        'type': 'string',
        'enum': <String>['FEELING', 'SLEEP'],
      },
      'LoginDTO': <String, dynamic>{
        'type': 'object',
        'properties': <String, dynamic>{
          'height': <String, dynamic>{'type': 'number'},
        },
      },
      'CmsOnlyDTO': <String, dynamic>{
        'type': 'object',
        'properties': <String, dynamic>{'nested': _ref('CmsNestedDTO')},
      },
      'CmsNestedDTO': <String, dynamic>{'type': 'object'},
    },
  },
};

Map<String, dynamic> _schemas(Map<String, dynamic> spec) =>
    spec['components']['schemas'] as Map<String, dynamic>;

void main() {
  group('normalizeForApp', () {
    test(
      'remove operações de esquemas excluídos, seus schemas, esquema e tags',
      () {
        final Map<String, dynamic> out = normalizeForApp(_spec());

        expect(
          (out['paths'] as Map<String, dynamic>).keys,
          isNot(contains('/api/internal/users')),
        );
        expect(
          _schemas(out).keys,
          isNot(anyOf(contains('CmsOnlyDTO'), contains('CmsNestedDTO'))),
        );
        expect(
          (out['components']['securitySchemes'] as Map<String, dynamic>).keys,
          <String>['access-token'],
        );
        expect(
          (out['tags'] as List<dynamic>).map(
            (dynamic t) => (t as Map<String, dynamic>)['name'],
          ),
          <String>['SymptomCategoryController'],
        );
      },
    );

    test('achata allOf aninhado em schemas nomeados pelo operationId', () {
      final Map<String, dynamic> out = normalizeForApp(_spec());
      final Map<String, dynamic> schemas = _schemas(out);

      expect(countAllOf(out), 0);
      final Map<String, dynamic> response =
          schemas['SymptomCategoryFindPagedResponse'] as Map<String, dynamic>;
      expect(response['required'], <String>['success']);
      expect((response['properties'] as Map<String, dynamic>).keys, <String>[
        'success',
        'response',
      ]);
      expect(
        response['properties']['response'],
        _ref('SymptomCategoryFindPagedResponsePayload'),
      );

      final Map<String, dynamic> payload =
          schemas['SymptomCategoryFindPagedResponsePayload']
              as Map<String, dynamic>;
      expect(payload['required'], <String>['total']);
      expect(payload['properties']['data'], <String, dynamic>{
        'type': 'array',
        'items': _ref('SymptomCategoryResponseDTO'),
      });
    });

    test('allOf anulável mantém o nullable ao virar referência', () {
      final Map<String, dynamic> schemas = _schemas(normalizeForApp(_spec()));

      expect(
        schemas['SymptomCategoryResponseDTO']['properties']['parent'],
        <String, dynamic>{
          ..._ref('SymptomCategoryResponseDTOParent'),
          'nullable': true,
        },
      );
      expect(
        (schemas['SymptomCategoryResponseDTOParent']
            as Map<String, dynamic>)['required'],
        <String>['total'],
      );
    });

    test('allOf de um enum mantém a referência ao enum, não vira objeto', () {
      final Map<String, dynamic> schemas = _schemas(normalizeForApp(_spec()));

      expect(
        schemas['SymptomCategoryResponseDTO']['properties']['step'],
        <String, dynamic>{
          ..._ref('StepEnum'),
          'description': 'Último step',
          'nullable': true,
        },
      );
      expect(schemas.containsKey('SymptomCategoryResponseDTOStep'), isFalse);
      expect(schemas['StepEnum']['type'], 'string');
    });

    test('mantém schemas alcançáveis e não altera a entrada', () {
      final Map<String, dynamic> input = _spec();
      final Map<String, dynamic> out = normalizeForApp(input);

      expect(_schemas(out).keys, contains('SymptomCategoryResponseDTO'));
      expect(_schemas(input).keys, contains('CmsOnlyDTO'));
      expect(countAllOf(input), greaterThan(0));
    });

    test('troca enum de string por String com os valores na descrição', () {
      final Map<String, dynamic> spec = _spec();
      _schemas(
        spec,
      )['SymptomCategoryResponseDTO']['properties']['code'] = <String, dynamic>{
        'type': 'string',
        'description': 'Categoria',
        'enum': <String>['HOT_FLASHES', 'SLEEP_CHANGES'],
      };
      final Map<String, dynamic> out = normalizeForApp(spec);

      expect(
        _schemas(out)['SymptomCategoryResponseDTO']['properties']['code'],
        <String, dynamic>{
          'type': 'string',
          'description': 'Categoria. Valores: HOT_FLASHES, SLEEP_CHANGES.',
        },
      );
    });

    test('poda schemas usados só como parte de allOf e é idempotente', () {
      final Map<String, dynamic> once = normalizeForApp(_spec());

      // PaginatedResponseDTO só existia dentro de allOf; depois do achatamento
      // ninguém mais o referencia. BaseResponse continua: o login o usa direto.
      expect(_schemas(once).keys, isNot(contains('PaginatedResponseDTO')));
      expect(_schemas(once).keys, contains('BaseResponse'));
      expect(normalizeForApp(once), once);
    });

    test('troca format date por string, sem tocar em date-time', () {
      final Map<String, dynamic> spec = _spec();
      final Map<String, dynamic> props =
          _schemas(spec)['SymptomCategoryResponseDTO']['properties']
              as Map<String, dynamic>;
      props['day'] = <String, dynamic>{
        'type': 'string',
        'format': 'date',
        'description': 'Dia da ocorrência',
      };
      props['at'] = <String, dynamic>{'type': 'string', 'format': 'date-time'};
      final Map<String, dynamic> out =
          _schemas(
                normalizeForApp(spec),
              )['SymptomCategoryResponseDTO']['properties']
              as Map<String, dynamic>;

      expect(out['day'], <String, dynamic>{
        'type': 'string',
        'description': 'Dia da ocorrência. Formato: YYYY-MM-DD.',
      });
      expect(out['at'], <String, dynamic>{
        'type': 'string',
        'format': 'date-time',
      });
    });

    test('é determinístico', () {
      expect(normalizeForApp(_spec()), normalizeForApp(_spec()));
    });
  });

  group('securedOperations', () {
    test('lista só operações com access-token, com caminho em regex', () {
      final List<SecuredOperation> secured = securedOperations(
        normalizeForApp(_spec()),
      );

      expect(
        secured.map((SecuredOperation o) => '${o.method} ${o.path}'),
        <String>['GET /api/symptom-category/find-paged'],
      );
    });
  });

  test('pascal remove Controller e capitaliza cada parte', () {
    expect(
      pascal('SymptomCategoryController_findPaged'),
      'SymptomCategoryFindPaged',
    );
    expect(pascal('user-profile'), 'UserProfile');
  });
}
