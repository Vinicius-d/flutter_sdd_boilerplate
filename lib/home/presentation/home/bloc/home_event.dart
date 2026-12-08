import 'package:equatable/equatable.dart';

sealed class HomeEvent extends Equatable {
  const HomeEvent();

  @override
  List<Object?> get props => <Object?>[];
}

/// Carrega (ou recarrega) o estado da API.
class HomeStatusRequested extends HomeEvent {
  const HomeStatusRequested();
}
