import 'package:dartz/dartz.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/logging/app_logger.dart';
import '../../domain/entities/route_result.dart';
import '../../domain/repositories/routing_repository.dart';
import '../datasources/routing_datasource.dart';

class RoutingRepositoryImpl implements RoutingRepository {
  final RoutingDataSource _dataSource;
  RoutingRepositoryImpl({required RoutingDataSource dataSource})
      : _dataSource = dataSource;

  @override
  Future<Either<Failure, RouteResult>> getRoute({
    required LatLng origin,
    required LatLng destination,
  }) async {
    try {
      final result =
          await _dataSource.getRoute(origin: origin, destination: destination);
      return Right(result);
    } on NetworkException catch (e) {
      AppLogger.w('getRoute network error', e.message);
      return Left(NetworkFailure(e.message));
    } catch (e) {
      AppLogger.e('getRoute unknown error', e);
      return Left(UnknownFailure(e.toString()));
    }
  }
}