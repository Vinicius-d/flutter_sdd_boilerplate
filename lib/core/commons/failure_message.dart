import 'package:flutter_sdd_boilerplate/core/errors/failures.dart';
import 'package:flutter_sdd_boilerplate/generated/strings.g.dart';

/// Texto do i18n exibido para uma [Failure]. A mensagem técnica da falha
/// nunca chega à tela.
extension FailureMessage on Failure {
  String localized(Translations t) => switch (this) {
    NetworkFailure() => t.common.errorNetwork,
    ApiFailure() || UnexpectedFailure() => t.common.errorGeneric,
  };
}
