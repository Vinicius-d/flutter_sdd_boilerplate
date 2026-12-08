import 'package:flutter_test/flutter_test.dart';

import '../../../scripts/bootstrap/src/rename.dart';

const RenamePlan _plan = RenamePlan(
  oldName: 'flutter_sdd_boilerplate',
  newName: 'meu_app',
  oldOrg: 'com.example',
  newOrg: 'com.acme',
  displayName: 'Meu App',
);

void main() {
  test('iosSuffix segue o formato do flutter create', () {
    expect(iosSuffix('flutter_sdd_boilerplate'), 'flutterSddBoilerplate');
    expect(iosSuffix('app'), 'app');
  });

  test('valida nome de pacote e org', () {
    expect(packageNamePattern.hasMatch('meu_app'), isTrue);
    expect(packageNamePattern.hasMatch('MeuApp'), isFalse);
    expect(orgPattern.hasMatch('com.acme'), isTrue);
    expect(orgPattern.hasMatch('acme'), isFalse);
  });

  test('troca imports do pacote', () {
    expect(
      renameContent(
        'lib/a.dart',
        "import 'package:flutter_sdd_boilerplate/app.dart';",
        _plan,
      ),
      "import 'package:meu_app/app.dart';",
    );
  });

  test('troca name do pubspec e remove o marcador resolvido', () {
    expect(
      renameContent(
        'pubspec.yaml',
        '# TODO(bootstrap): nome do pacote (scripts/bootstrap/rename.dart).\n'
            'name: flutter_sdd_boilerplate\n'
            'description: x\n',
        _plan,
      ),
      'name: meu_app\ndescription: x\n',
    );
  });

  test('troca applicationId, namespace e nome exibido dos flavors', () {
    const String gradle = '''
android {
    // TODO(bootstrap): namespace e applicationId definitivos (scripts/bootstrap/rename.dart).
    namespace = "com.example.flutter_sdd_boilerplate"
    defaultConfig {
        applicationId = "com.example.flutter_sdd_boilerplate"
    }
    productFlavors {
        create("dev") {
            dimension = "env"
            resValue("string", "app_name", "Boilerplate Dev")
        }
        create("prod") {
            dimension = "env"
            resValue("string", "app_name", "Boilerplate")
        }
    }
}
''';
    final String out = renameContent(
      'android/app/build.gradle.kts',
      gradle,
      _plan,
    );
    expect(out, isNot(contains('TODO(bootstrap)')));
    expect(out, contains('namespace = "com.acme.meu_app"'));
    expect(out, contains('applicationId = "com.acme.meu_app"'));
    expect(out, contains('resValue("string", "app_name", "Meu App Dev")'));
    expect(out, contains('resValue("string", "app_name", "Meu App")'));
  });

  test('troca bundle id e nomes do iOS', () {
    expect(
      renameContent(
        'ios/Runner.xcodeproj/project.pbxproj',
        'PRODUCT_BUNDLE_IDENTIFIER = com.example.flutterSddBoilerplate.RunnerTests;',
        _plan,
      ),
      'PRODUCT_BUNDLE_IDENTIFIER = com.acme.meuApp.RunnerTests;',
    );
    expect(
      renameContent(
        'ios/Runner/Info.plist',
        '<key>CFBundleDisplayName</key>\n\t<string>Flutter Sdd Boilerplate</string>\n'
            '<key>CFBundleName</key>\n\t<string>flutter_sdd_boilerplate</string>',
        _plan,
      ),
      '<key>CFBundleDisplayName</key>\n\t<string>Meu App</string>\n'
      '<key>CFBundleName</key>\n\t<string>meu_app</string>',
    );
  });
}
