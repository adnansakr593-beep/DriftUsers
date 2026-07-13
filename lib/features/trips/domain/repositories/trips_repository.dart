// import 'package:dartz/dartz.dart';
// import 'package:drift_app/features/trips/data/models/ride_active_trip_model.dart';
// import '../../../../core/error/failures.dart';

// abstract class TripsRepository {
//   Future<Either<Failure, String>> createRideRequest({
//     required String userId,
//     required String userName,
//     String? userPhoto,
//     required double userLat,
//     required double userLng,
//     required double destLat,
//     required double destLng,
//     required String destinationName,
//     required double distanceKm,
//     required double durationMin,
//     required double offeredPrice,
//     required String tripMode,
//   });

//   Future<Either<Failure, void>> cancelRideRequest(String requestId);

//   /// Stream ride_requests/{requestId} — transitions to trips doc on acceptance
//   Stream<Either<Failure, RiderActiveTripModel?>> watchRideRequest(
//       String requestId);

//   /// Stream trips/{tripId} directly — for after acceptance
//   Stream<Either<Failure, RiderActiveTripModel?>> watchTripDoc(String tripId);

//   /// Stream active trip by userId — for reconnect after app restart
//   Stream<Either<Failure, RiderActiveTripModel?>> watchActiveTrip(
//       String userId);
// }

import 'package:dartz/dartz.dart';
import 'package:drift_app/features/trips/data/models/ride_active_trip_model.dart';
import '../../../../core/error/failures.dart';

abstract class TripsRepository {
  Future<Either<Failure, String>> createRideRequest({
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
  });

  Future<Either<Failure, void>> cancelRideRequest(String requestId);

  /// Stream ride_requests/{requestId} — transitions to trips doc on acceptance
  Stream<Either<Failure, RiderActiveTripModel?>> watchRideRequest(
      String requestId);

  /// Stream trips/{tripId} directly — for after acceptance
  Stream<Either<Failure, RiderActiveTripModel?>> watchTripDoc(String tripId);

  /// Stream active trip by userId — for reconnect after app restart
  Stream<Either<Failure, RiderActiveTripModel?>> watchActiveTrip(
      String userId);

  /// Stream this rider's completed/cancelled trip history
  Stream<Either<Failure, List<RiderActiveTripModel>>> watchTripHistory(
      String userId);
}