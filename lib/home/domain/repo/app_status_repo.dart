import 'package:flutter_sdd_boilerplate/core/utils/type_def.dart';
import 'package:flutter_sdd_boilerplate/home/domain/entity/app_status.dart';

abstract class AppStatusRepo {
  ResultFuture<AppStatus> getAppStatus();
}
