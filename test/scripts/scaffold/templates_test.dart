import 'package:flutter_test/flutter_test.dart';

import '../../../scripts/architecture/src/rules.dart';
import '../../../scripts/scaffold/src/templates.dart';

void main() {
  test('converte snake_case', () {
    expect(pascalCase('user_profile'), 'UserProfile');
    expect(camelCase('user_profile'), 'userProfile');
    expect(featureNamePattern.hasMatch('user_profile'), isTrue);
    expect(featureNamePattern.hasMatch('UserProfile'), isFalse);
    expect(featureNamePattern.hasMatch('user__profile'), isFalse);
  });

  test('gera camadas, i18n e testes da feature sem tokens restantes', () {
    final Map<String, String> files = featureFiles('meu_app', 'user_profile');

    expect(
      files.keys,
      containsAll(<String>[
        'lib/user_profile/domain/usecases/get_user_profile.dart',
        'lib/user_profile/data/repo/user_profile_repo_impl.dart',
        'lib/user_profile/presentation/user_profile/bloc/user_profile_bloc.dart',
        'lib/user_profile/presentation/user_profile/user_profile_page.dart',
        'lib/i18n/userProfile_pt_BR.i18n.csv',
        'test/user_profile/presentation/user_profile/user_profile_page_text_scale_test.dart',
      ]),
    );
    for (final MapEntry<String, String> entry in files.entries) {
      expect(
        entry.value,
        isNot(matches(RegExp('__(pkg|f|P|c)__'))),
        reason: entry.key,
      );
    }
    expect(
      files['lib/user_profile/presentation/user_profile/user_profile_page.dart'],
      contains('context.t.userProfile.title'),
    );
  });

  test('o código gerado respeita as regras de arquitetura', () {
    final Map<String, String> files = featureFiles('meu_app', 'user_profile');
    for (final MapEntry<String, String> entry in files.entries) {
      expect(checkFile(entry.key, entry.value), isEmpty, reason: entry.key);
    }
  });
}
