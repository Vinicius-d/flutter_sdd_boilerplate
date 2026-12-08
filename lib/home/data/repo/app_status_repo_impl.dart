import 'package:dartz/dartz.dart';
import 'package:flutter_sdd_boilerplate/core/errors/exceptions.dart';
import 'package:flutter_sdd_boilerplate/core/errors/failures.dart';
import 'package:flutter_sdd_boilerplate/core/utils/type_def.dart';
import 'package:flutter_sdd_boilerplate/home/data/data_source/app_status_remote_data_source.dart';
import 'package:flutter_sdd_boilerplate/home/domain/entity/app_status.dart';
import 'package:flutter_sdd_boilerplate/home/domain/repo/app_status_repo.dart';

class AppStatusRepoImpl implements AppStatusRepo {
  const AppStatusRepoImpl(this._remote);

  final AppStatusRemoteDataSource _remote;

  @override
  ResultFuture<AppStatus> getAppStatus() async {
    try {
      return Right<Failure, AppStatus>(await _remote.getAppStatus());
    } on ApiException catch (error) {
      return Left<Failure, AppStatus>(ApiFailure.fromException(error));
    } on NetworkException catch (error) {
      return Left<Failure, AppStatus>(NetworkFailure.fromException(error));
    }
  }
}
