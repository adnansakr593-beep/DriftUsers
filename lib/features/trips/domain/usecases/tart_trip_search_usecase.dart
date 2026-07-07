import 'package:dartz/dartz.dart';
import 'package:drift_app/core/error/failures.dart';
import 'package:drift_app/features/trips/domain/repositories/trips_repository.dart';


class StartTripSearchUseCase {
  final TripsRepository _repository;
  StartTripSearchUseCase(this._repository);

  Future<Either<Failure, String>> call({
    required String userId,
    required String userName,
    String? userPhoto,
    required double userLat,
    required double userLng,
    required double destLat,
    required double destLng,
    required String destinationName,
    required double distanceKm,
    required double durationMin,
    required double offeredPrice,
    required String tripMode,
  }) =>
      _repository.createRideRequest(
        userId: userId,
        userName: userName,
        userPhoto: userPhoto,
        userLat: userLat,
        userLng: userLng,
        destLat: destLat,
        destLng: destLng,
        destinationName: destinationName,
        distanceKm: distanceKm,
        durationMin: durationMin,
        offeredPrice: offeredPrice,
        tripMode: tripMode,
      );
}