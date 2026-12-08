import 'package:flutter_sdd_boilerplate/core/utils/type_def.dart';
import 'package:flutter_sdd_boilerplate/domain/usecases/usecases.dart';
import 'package:flutter_sdd_boilerplate/home/domain/entity/app_status.dart';
import 'package:flutter_sdd_boilerplate/home/domain/repo/app_status_repo.dart';

class GetAppStatus extends UsecaseWithoutParams<AppStatus> {
  const GetAppStatus(this._repo);

  final AppStatusRepo _repo;

  @override
  ResultFuture<AppStatus> call() => _repo.getAppStatus();
}
