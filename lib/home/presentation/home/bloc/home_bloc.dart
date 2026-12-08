import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_sdd_boilerplate/core/errors/failures.dart';
import 'package:flutter_sdd_boilerplate/home/domain/entity/app_status.dart';
import 'package:flutter_sdd_boilerplate/home/domain/usecases/get_app_status.dart';
import 'package:flutter_sdd_boilerplate/home/presentation/home/bloc/home_event.dart';
import 'package:flutter_sdd_boilerplate/home/presentation/home/bloc/home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc(this._getAppStatus) : super(const HomeState()) {
    on<HomeStatusRequested>(_onStatusRequested);
  }

  final GetAppStatus _getAppStatus;

  Future<void> _onStatusRequested(
    HomeStatusRequested event,
    Emitter<HomeState> emit,
  ) async {
    emit(state.copyWith(status: HomeStatus.loading));
    final Either<Failure, AppStatus> result = await _getAppStatus();
    result.fold(
      (Failure failure) =>
          emit(state.copyWith(status: HomeStatus.failure, failure: failure)),
      (AppStatus appStatus) => emit(
        state.copyWith(status: HomeStatus.success, appStatus: appStatus),
      ),
    );
  }
}
