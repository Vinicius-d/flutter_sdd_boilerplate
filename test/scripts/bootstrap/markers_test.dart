import 'package:flutter_test/flutter_test.dart';

import '../../../scripts/bootstrap/src/markers.dart';

void main() {
  test('encontra marcadores com descrição e a linha correta', () {
    final List<Marker> markers = findMarkers('lib/a.dart', '''
void a() {}
// TODO(bootstrap): URL da API.
// TODO(bootstrap) sem dois-pontos não é marcador
''');
    expect(markers.map((Marker m) => m.line), <int>[2]);
    expect(
      markers.single.toString(),
      'lib/a.dart:2 // TODO(bootstrap): URL da API.',
    );
  });

  test('menções sem descrição, como em documentação, não contam', () {
    expect(findMarkers('docs/a.md', 'Procure por `TODO(bootstrap)`.'), isEmpty);
  });

  test('o próprio mecanismo e o checklist ficam fora da varredura', () {
    expect(isMarkerCandidate('scripts/bootstrap/src/markers.dart'), isFalse);
    expect(
      isMarkerCandidate('test/scripts/bootstrap/markers_test.dart'),
      isFalse,
    );
    expect(isMarkerCandidate(bootstrapChecklist), isFalse);
    expect(isMarkerCandidate('lib/core/config/environment.dart'), isTrue);
    expect(isMarkerCandidate('android/app/build.gradle.kts'), isTrue);
    expect(isMarkerCandidate('assets/logo.png'), isFalse);
  });
}
