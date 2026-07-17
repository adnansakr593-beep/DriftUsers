import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../repositories/trips_repository.dart';

class CancelRideRequestUseCase {
  final TripsRepository _repository;
  CancelRideRequestUseCase(this._repository);

  Future<Either<Failure, void>> call(
    String requestId, {
    String? tripId,
    String? driverId,
  }) =>
      _repository.cancelRideRequest(
        requestId,
        tripId: tripId,
        driverId: driverId,
      );
}