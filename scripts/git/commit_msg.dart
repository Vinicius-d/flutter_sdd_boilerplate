// Valida a mensagem de commit (Conventional Commits). Chamado pelo hook
// .githooks/commit-msg com o caminho do arquivo da mensagem.
//
//   dart run scripts/git/commit_msg.dart <arquivo>
import 'dart:io';

import 'src/commit_message.dart';

void main(List<String> args) {
  if (args.length != 1) {
    stderr.writeln('Uso: dart run scripts/git/commit_msg.dart <arquivo>');
    exitCode = 2;
    return;
  }
  final String? error = validateCommitMessage(
    File(args.single).readAsStringSync(),
  );
  if (error != null) {
    stderr
      ..writeln('commit-msg: $error')
      ..writeln('Contorno pontual: git commit --no-verify.');
    exitCode = 1;
  }
}
