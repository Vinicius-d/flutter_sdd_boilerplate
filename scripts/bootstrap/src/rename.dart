// Substituições do rename do boilerplate, sem I/O (testadas em
// test/scripts/bootstrap/rename_test.dart).

/// Nome de pacote Dart válido.
final RegExp packageNamePattern = RegExp(r'^[a-z][a-z0-9_]*$');

/// Org em notação reversa de domínio (`com.acme`).
final RegExp orgPattern = RegExp(r'^[a-z][a-z0-9]*(\.[a-z][a-z0-9_]*)+$');

/// `meu_app` → `meuApp` (formato do bundle id que o `flutter create` usa no
/// iOS).
String iosSuffix(String packageName) {
  final List<String> parts = packageName.split('_');
  return parts.first +
      parts
          .skip(1)
          .where((String part) => part.isNotEmpty)
          .map((String part) => part[0].toUpperCase() + part.substring(1))
          .join();
}

class RenamePlan {
  const RenamePlan({
    required this.oldName,
    required this.newName,
    required this.oldOrg,
    required this.newOrg,
    required this.displayName,
  });

  final String oldName;
  final String newName;
  final String oldOrg;
  final String newOrg;
  final String displayName;

  String get oldAndroidId => '$oldOrg.$oldName';
  String get newAndroidId => '$newOrg.$newName';
  String get oldIosId => '$oldOrg.${iosSuffix(oldName)}';
  String get newIosId => '$newOrg.${iosSuffix(newName)}';
}

/// Linha de marcador resolvida pelo próprio rename (`(rename.dart)` no texto).
final RegExp _renameMarker = RegExp(
  r'^[ \t]*(#|//) TODO\(bootstrap\):[^\n]*rename\.dart[^\n]*\n',
  multiLine: true,
);

final RegExp _devAppName = RegExp(
  r'resValue\("string", "app_name", "[^"]*"\)(?=\s*\n\s*\}\s*\n\s*create\("prod"\))',
);
final RegExp _prodAppName = RegExp(
  r'(create\("prod"\)\s*\{[^}]*resValue\("string", "app_name", ")[^"]*("\))',
);

/// Conteúdo de [file] (caminho relativo com `/`) depois do rename.
String renameContent(String file, String content, RenamePlan plan) {
  String out = content
      .replaceAll('package:${plan.oldName}/', 'package:${plan.newName}/')
      .replaceAll(plan.oldAndroidId, plan.newAndroidId)
      .replaceAll(plan.oldIosId, plan.newIosId);

  if (file == 'pubspec.yaml') {
    out = out
        .replaceFirst(_renameMarker, '')
        .replaceFirst(
          RegExp('^name: ${RegExp.escape(plan.oldName)}\$', multiLine: true),
          'name: ${plan.newName}',
        );
  }
  if (file == 'android/app/build.gradle.kts') {
    out = out
        .replaceFirst(_renameMarker, '')
        .replaceFirst(
          _devAppName,
          'resValue("string", "app_name", "${plan.displayName} Dev")',
        )
        .replaceFirstMapped(
          _prodAppName,
          (Match m) => '${m.group(1)}${plan.displayName}${m.group(2)}',
        );
  }
  if (file == 'ios/Runner/Info.plist') {
    out = out
        .replaceAllMapped(
          RegExp(r'(<key>CFBundleDisplayName</key>\s*<string>)[^<]*'),
          (Match m) => '${m.group(1)}${plan.displayName}',
        )
        .replaceAllMapped(
          RegExp(r'(<key>CFBundleName</key>\s*<string>)[^<]*'),
          (Match m) => '${m.group(1)}${plan.newName}',
        );
  }
  return out;
}
