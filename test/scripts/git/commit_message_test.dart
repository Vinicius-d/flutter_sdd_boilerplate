import 'package:flutter_test/flutter_test.dart';

import '../../../scripts/git/src/commit_message.dart';

void main() {
  test('aceita Conventional Commits com e sem escopo', () {
    expect(validateCommitMessage('feat: adiciona tela'), isNull);
    expect(validateCommitMessage('fix(home): corrige retry\n\ncorpo'), isNull);
    expect(validateCommitMessage('refactor(core/api)!: troca client'), isNull);
  });

  test('aceita mensagens geradas pelo Git', () {
    expect(validateCommitMessage("Merge branch 'main' into feat/x"), isNull);
    expect(validateCommitMessage('fixup! feat: adiciona tela'), isNull);
  });

  test('ignora comentários do editor antes do cabeçalho', () {
    expect(validateCommitMessage('# comentário\nchore: ajusta lint'), isNull);
  });

  test('rejeita tipo desconhecido, descrição ausente e mensagem vazia', () {
    expect(validateCommitMessage('feature: x'), contains('Conventional'));
    expect(validateCommitMessage('feat:'), contains('Conventional'));
    expect(validateCommitMessage('Atualiza tela'), contains('Conventional'));
    expect(validateCommitMessage('# só comentário\n'), contains('vazia'));
  });

  test('rejeita cabeçalho longo demais', () {
    expect(
      validateCommitMessage('feat: ${'x' * maxHeaderLength}'),
      contains('máximo'),
    );
  });
}
