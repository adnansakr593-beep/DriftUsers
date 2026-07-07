import 'package:dartz/dartz.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/error/failures.dart';
import '../entities/route_result.dart';
import '../repositories/routing_repository.dart';

class GetRouteUseCase {
  final RoutingRepository _repository;
  GetRouteUseCase(this._repository);

  Future<Either<Failure, RouteResult>> call({
    required LatLng origin,
    required LatLng destination,
  }) =>
      _repository.getRoute(origin: origin, destination: destination);
}