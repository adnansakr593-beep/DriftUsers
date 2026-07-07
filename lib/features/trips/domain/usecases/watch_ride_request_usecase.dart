import 'package:dartz/dartz.dart';
import 'package:drift_app/features/trips/data/models/ride_active_trip_model.dart';
import '../../../../core/error/failures.dart';
import '../repositories/trips_repository.dart';

class WatchRideRequestUseCase {
  final TripsRepository _repository;
  WatchRideRequestUseCase(this._repository);

  Stream<Either<Failure, RiderActiveTripModel?>> call(String requestId) =>
      _repository.watchRideRequest(requestId);
}