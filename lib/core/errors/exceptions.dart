import 'package:equatable/equatable.dart';

/// Resposta da API com status de erro (4xx/5xx).
class ApiException extends Equatable implements Exception {
  const ApiException({required this.message, required this.statusCode});

  final String message;
  final int statusCode;

  @override
  List<Object?> get props => <Object?>[message, statusCode];
}

/// Falha de transporte: sem conexão, timeout ou request cancelada.
class NetworkException extends Equatable implements Exception {
  const NetworkException(this.message);

  final String message;

  @override
  List<Object?> get props => <Object?>[message];
}
