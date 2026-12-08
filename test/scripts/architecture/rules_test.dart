import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../../scripts/architecture/src/check_architecture.dart';
import '../../../scripts/architecture/src/rules.dart';

List<String> _rules(String file, String content) =>
    checkFile(file, content).map((ArchitectureViolation v) => v.rule).toList();

void main() {
  group('service locator', () {
    test('é permitido nos composition roots', () {
      expect(
        _rules('lib/core/di/service_locator.dart', 'final A a = sl<A>();'),
        isEmpty,
      );
      expect(
        _rules('lib/core/routes/app_router.dart', 'HomeBloc(sl())'),
        isEmpty,
      );
    });

    test('é proibido em páginas, Blocs e repositórios', () {
      expect(
        _rules('lib/home/presentation/home/home_page.dart', 'sl<A>()'),
        <String>['service-locator'],
      );
      expect(
        _rules('lib/home/data/repo/x.dart', 'GetIt.instance.get<A>()'),
        <String>['service-locator'],
      );
      expect(
        _rules('lib/home/domain/usecases/x.dart', 'GetIt.I<A>()'),
        <String>['service-locator'],
      );
    });

    test('ignora identificadores parecidos e comentários', () {
      expect(_rules('lib/a/x.dart', 'final int total = model.sl(1);'), isEmpty);
      expect(_rules('lib/a/x.dart', 'void isl() {}'), isEmpty);
      expect(
        _rules('lib/a/x.dart', '// sl<A>() fica no service locator'),
        isEmpty,
      );
    });
  });

  group('camadas', () {
    test('domínio não importa Flutter, Dio nem outras camadas', () {
      expect(
        _rules('lib/home/domain/entity/a.dart', '''
import 'package:material_ui/material_ui.dart';
import 'package:dio/dio.dart';
import 'package:app/home/data/repo/a_impl.dart';
import 'package:app/home/presentation/home/home_page.dart';
import 'package:equatable/equatable.dart';
'''),
        <String>[
          'layer-domain',
          'layer-domain',
          'layer-domain',
          'layer-domain',
        ],
      );
    });

    test('apresentação não importa data/ nem a API', () {
      expect(
        _rules('lib/home/presentation/home/home_page.dart', '''
import 'package:app/home/data/data_source/a.dart';
import 'package:app/core/api/generated/app_api.dart';
import 'package:app/home/domain/usecases/get_a.dart';
'''),
        <String>['layer-presentation', 'layer-presentation'],
      );
    });

    test('dados não importam presentation/', () {
      expect(
        _rules(
          'lib/home/data/repo/a.dart',
          "import 'package:app/home/presentation/home/bloc/x.dart';",
        ),
        <String>['layer-data'],
      );
    });

    test('GetX é proibido em qualquer camada', () {
      expect(
        _rules('lib/core/a.dart', "import 'package:get/get.dart';"),
        <String>['getx'],
      );
    });
  });

  test('código gerado e arquivos fora de lib/ ficam fora', () {
    expect(_rules('lib/generated/strings.g.dart', 'sl<A>()'), isEmpty);
    expect(_rules('lib/core/api/generated/app_api.dart', 'sl<A>()'), isEmpty);
    expect(_rules('test/a_test.dart', 'sl<A>()'), isEmpty);
  });

  test('lib/ real do repositório respeita a arquitetura', () {
    expect(
      checkArchitecture(Directory.current.path)
          .map((ArchitectureViolation v) => v.toString()),
      isEmpty,
    );
  });
}
