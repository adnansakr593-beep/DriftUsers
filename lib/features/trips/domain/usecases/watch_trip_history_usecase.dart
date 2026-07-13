import 'package:dartz/dartz.dart';
import 'package:drift_app/features/trips/data/models/ride_active_trip_model.dart';
import '../../../../core/error/failures.dart';
import '../repositories/trips_repository.dart';

class WatchTripHistoryUseCase {
  final TripsRepository _repository;
  WatchTripHistoryUseCase(this._repository);

  Stream<Either<Failure, List<RiderActiveTripModel>>> call(String userId) =>
      _repository.watchTripHistory(userId);
}