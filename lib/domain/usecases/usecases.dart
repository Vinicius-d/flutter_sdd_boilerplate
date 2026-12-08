import 'package:flutter_sdd_boilerplate/core/utils/type_def.dart';

/// Base dos use cases: uma ação de negócio por classe, retornando
/// `Either<Failure, T>`.
abstract class UsecaseWithParams<T, Params> {
  const UsecaseWithParams();

  ResultFuture<T> call(Params params);
}

abstract class UsecaseWithoutParams<T> {
  const UsecaseWithoutParams();

  ResultFuture<T> call();
}
