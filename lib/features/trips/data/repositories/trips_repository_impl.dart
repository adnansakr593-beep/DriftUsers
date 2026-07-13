// import 'package:dartz/dartz.dart';
// import 'package:drift_app/features/trips/data/models/ride_active_trip_model.dart';
// import 'package:latlong2/latlong.dart';
// import '../../../../core/error/exceptions.dart';
// import '../../../../core/error/failures.dart';
// import '../../../../core/logging/app_logger.dart';
// import '../../domain/repositories/trips_repository.dart';
// import '../datasources/trips_datasource.dart';
// import '../models/ride_request_model.dart';

// class TripsRepositoryImpl implements TripsRepository {
//   final TripsDataSource _dataSource;
//   TripsRepositoryImpl({required TripsDataSource dataSource})
//       : _dataSource = dataSource;

//   @override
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
//   }) async {
//     try {
//       final model = RideRequestModel(
//         id: '',
//         userId: userId,
//         userName: userName,
//         userPhoto: userPhoto,
//         userLocation: LatLng(userLat, userLng),
//         destination: LatLng(destLat, destLng),
//         destinationName: destinationName,
//         distanceKm: distanceKm,
//         durationMin: durationMin,
//         offeredPrice: offeredPrice,
//         tripMode: tripMode,
//         status: 'pending',
//         createdAt: DateTime.now(),
//       );
//       final id = await _dataSource.createRideRequest(model);
//       return Right(id);
//     } on AuthException catch (e) {
//       return Left(AuthFailure(e.message));
//     } on ServerException catch (e) {
//       return Left(ServerFailure(e.message));
//     } catch (e) {
//       AppLogger.e('createRideRequest error', e);
//       return Left(UnknownFailure(e.toString()));
//     }
//   }

//   @override
//   Future<Either<Failure, void>> cancelRideRequest(String requestId) async {
//     try {
//       await _dataSource.cancelRideRequest(requestId);
//       return const Right(null);
//     } on ServerException catch (e) {
//       return Left(ServerFailure(e.message));
//     } catch (e) {
//       return Left(UnknownFailure(e.toString()));
//     }
//   }

//   @override
//   Stream<Either<Failure, RiderActiveTripModel?>> watchRideRequest(
//       String requestId) {
//     return _dataSource
//         .watchRideRequest(requestId)
//         .map<Either<Failure, RiderActiveTripModel?>>((m) => Right(m))
//         .handleError(
//             (e) => Left<Failure, RiderActiveTripModel?>(ServerFailure(e.toString())));
//   }

//   @override
//   Stream<Either<Failure, RiderActiveTripModel?>> watchTripDoc(String tripId) {
//     return _dataSource
//         .watchTripDoc(tripId)
//         .map<Either<Failure, RiderActiveTripModel?>>((m) => Right(m))
//         .handleError(
//             (e) => Left<Failure, RiderActiveTripModel?>(ServerFailure(e.toString())));
//   }

//   @override
//   Stream<Either<Failure, RiderActiveTripModel?>> watchActiveTrip(
//       String userId) {
//     return _dataSource
//         .watchActiveTrip(userId)
//         .map<Either<Failure, RiderActiveTripModel?>>((m) => Right(m))
//         .handleError(
//             (e) => Left<Failure, RiderActiveTripModel?>(ServerFailure(e.toString())));
//   }
// }

import 'package:dartz/dartz.dart';
import 'package:drift_app/features/trips/data/models/ride_active_trip_model.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/logging/app_logger.dart';
import '../../domain/repositories/trips_repository.dart';
import '../datasources/trips_datasource.dart';
import '../models/ride_request_model.dart';

class TripsRepositoryImpl implements TripsRepository {
  final TripsDataSource _dataSource;
  TripsRepositoryImpl({required TripsDataSource dataSource})
      : _dataSource = dataSource;

  @override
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
  }) async {
    try {
      final model = RideRequestModel(
        id: '',
        userId: userId,
        userName: userName,
        userPhoto: userPhoto,
        userLocation: LatLng(userLat, userLng),
        destination: LatLng(destLat, destLng),
        destinationName: destinationName,
        distanceKm: distanceKm,
        durationMin: durationMin,
        offeredPrice: offeredPrice,
        tripMode: tripMode,
        status: 'pending',
        createdAt: DateTime.now(),
      );
      final id = await _dataSource.createRideRequest(model);
      return Right(id);
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.e('createRideRequest error', e);
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> cancelRideRequest(String requestId) async {
    try {
      await _dataSource.cancelRideRequest(requestId);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Stream<Either<Failure, RiderActiveTripModel?>> watchRideRequest(
      String requestId) {
    return _dataSource
        .watchRideRequest(requestId)
        .map<Either<Failure, RiderActiveTripModel?>>((m) => Right(m))
        .handleError(
            (e) => Left<Failure, RiderActiveTripModel?>(ServerFailure(e.toString())));
  }

  @override
  Stream<Either<Failure, RiderActiveTripModel?>> watchTripDoc(String tripId) {
    return _dataSource
        .watchTripDoc(tripId)
        .map<Either<Failure, RiderActiveTripModel?>>((m) => Right(m))
        .handleError(
            (e) => Left<Failure, RiderActiveTripModel?>(ServerFailure(e.toString())));
  }

  @override
  Stream<Either<Failure, RiderActiveTripModel?>> watchActiveTrip(
      String userId) {
    return _dataSource
        .watchActiveTrip(userId)
        .map<Either<Failure, RiderActiveTripModel?>>((m) => Right(m))
        .handleError(
            (e) => Left<Failure, RiderActiveTripModel?>(ServerFailure(e.toString())));
  }

  @override
  Stream<Either<Failure, List<RiderActiveTripModel>>> watchTripHistory(
      String userId) {
    return _dataSource
        .watchTripHistory(userId)
        .map<Either<Failure, List<RiderActiveTripModel>>>((list) => Right(list))
        .handleError((e) => Left<Failure, List<RiderActiveTripModel>>(
            ServerFailure(e.toString())));
  }
}