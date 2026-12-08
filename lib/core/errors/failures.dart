import 'package:equatable/equatable.dart';
import 'package:flutter_sdd_boilerplate/core/errors/exceptions.dart';

/// Falha devolvida pelos repositórios no `Left` do `Either`. A mensagem é
/// diagnóstica: a UI mostra textos do i18n, nunca a resposta bruta da API
/// (security-policy.md).
sealed class Failure extends Equatable {
  const Failure({required this.message});

  final String message;

  @override
  List<Object?> get props => <Object?>[message];
}

class ApiFailure extends Failure {
  const ApiFailure({required super.message, required this.statusCode});

  ApiFailure.fromException(ApiException exception)
    : this(message: exception.message, statusCode: exception.statusCode);

  final int statusCode;

  @override
  List<Object?> get props => <Object?>[message, statusCode];
}

class NetworkFailure extends Failure {
  const NetworkFailure({required super.message});

  NetworkFailure.fromException(NetworkException exception)
    : this(message: exception.message);
}

class UnexpectedFailure extends Failure {
  const UnexpectedFailure({required super.message});
}
