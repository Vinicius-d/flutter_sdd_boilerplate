import 'package:equatable/equatable.dart';

/// Estado da API exibido na Home (feature de exemplo do boilerplate).
class AppStatus extends Equatable {
  const AppStatus({required this.status, required this.version});

  final String status;
  final String version;

  @override
  List<Object?> get props => <Object?>[status, version];
}
