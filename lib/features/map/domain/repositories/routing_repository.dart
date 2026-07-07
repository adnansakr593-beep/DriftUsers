import 'package:dartz/dartz.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/error/failures.dart';
import '../entities/route_result.dart';

abstract class RoutingRepository {
  Future<Either<Failure, RouteResult>> getRoute({
    required LatLng origin,
    required LatLng destination,
  });
}