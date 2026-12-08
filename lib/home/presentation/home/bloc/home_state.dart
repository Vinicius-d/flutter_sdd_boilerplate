import 'package:equatable/equatable.dart';
import 'package:flutter_sdd_boilerplate/core/errors/failures.dart';
import 'package:flutter_sdd_boilerplate/home/domain/entity/app_status.dart';

enum HomeStatus { initial, loading, success, failure }

class HomeState extends Equatable {
  const HomeState({
    this.status = HomeStatus.initial,
    this.appStatus,
    this.failure,
  });

  final HomeStatus status;
  final AppStatus? appStatus;
  final Failure? failure;

  HomeState copyWith({
    HomeStatus? status,
    AppStatus? appStatus,
    Failure? failure,
  }) {
    return HomeState(
      status: status ?? this.status,
      appStatus: appStatus ?? this.appStatus,
      failure: failure,
    );
  }

  @override
  List<Object?> get props => <Object?>[status, appStatus, failure];
}
