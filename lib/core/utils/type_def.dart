import 'package:dartz/dartz.dart';
import 'package:flutter_sdd_boilerplate/core/errors/failures.dart';

typedef ResultFuture<T> = Future<Either<Failure, T>>;
typedef ResultVoid = ResultFuture<void>;
