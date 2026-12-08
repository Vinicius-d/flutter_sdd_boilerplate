import 'dart:io';

void main() {
  final File pubspec = File('pubspec.yaml');
  if (!pubspec.existsSync()) {
    stderr.writeln('pubspec.yaml not found. Run from project root.');
    exit(1);
  }

  final RegExpMatch? versionLine = pubspec
      .readAsLinesSync()
      .map(
        (String line) =>
            RegExp(r'^version:\s*(\d+\.\d+\.\d+)(?:\+(\d+))?').firstMatch(line),
      )
      .whereType<RegExpMatch>()
      .firstOrNull;

  if (versionLine == null) {
    stderr.writeln('Could not parse version from pubspec.yaml.');
    exit(1);
  }

  final String version = versionLine.group(1)!;
  final String? buildNumber = versionLine.group(2);

  final File env = File('.env');
  List<String> lines = env.existsSync() ? env.readAsLinesSync() : <String>[];

  String upsert(List<String> l, String key, String value) {
    return l.any((String e) => e.startsWith('$key='))
        ? l
              .map((String e) => e.startsWith('$key=') ? '$key=$value' : e)
              .join('\n')
        : <String>[...l, '$key=$value'].join('\n');
  }

  String updated = upsert(lines, 'APP_VERSION', version);
  lines = updated.split('\n');

  if (buildNumber != null) {
    updated = upsert(lines, 'APP_BUILD_NUMBER', buildNumber);
    stdout.writeln('APP_BUILD_NUMBER set to $buildNumber in .env');
  }

  env.writeAsStringSync('$updated\n');
  stdout.writeln('APP_VERSION set to $version in .env');
}
