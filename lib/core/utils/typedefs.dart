import 'package:dartz/dartz.dart';
import '../error/failures.dart';

typedef EitherFailure<T> = Future<Either<Failure, T>>;
typedef ResultStream<T> = Stream<Either<Failure, T>>;