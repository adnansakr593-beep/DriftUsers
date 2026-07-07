// lib/shared/services/functions_service.dart

import 'package:cloud_functions/cloud_functions.dart';
import 'package:latlong2/latlong.dart';
import '../../core/error/exceptions.dart';
import '../../core/logging/app_logger.dart';

class FunctionsService {
  FunctionsService._();
  static final FunctionsService instance = FunctionsService._();

  final FirebaseFunctions _functions = FirebaseFunctions.instance;

  Future<String> acceptRideRequest(String requestId) async {
    AppLogger.d('Calling acceptRideRequest', requestId);
    try {
      final result = await _functions
          .httpsCallable('acceptRideRequest')
          .call({'requestId': requestId});
      return result.data['tripId'] as String;
    } on FirebaseFunctionsException catch (e) {
      AppLogger.e('acceptRideRequest failed', '${e.code}: ${e.message}');
      throw ServerException(e.message ?? 'Failed to accept ride');
    }
  }

  Future<double> completeTrip(String tripId) async {
    AppLogger.d('Calling completeTrip', tripId);
    try {
      final result = await _functions
          .httpsCallable('completeTrip')
          .call({'tripId': tripId});
      return (result.data['earnedAmount'] as num).toDouble();
    } on FirebaseFunctionsException catch (e) {
      AppLogger.e('completeTrip failed', '${e.code}: ${e.message}');
      throw ServerException(e.message ?? 'Failed to complete trip');
    }
  }

  Future<void> cancelTrip(String tripId, {String reason = ''}) async {
    AppLogger.d('Calling cancelTrip', tripId);
    try {
      await _functions.httpsCallable('cancelTrip').call({
        'tripId': tripId,
        'reason': reason,
      });
    } on FirebaseFunctionsException catch (e) {
      AppLogger.e('cancelTrip failed', '${e.code}: ${e.message}');
      throw ServerException(e.message ?? 'Failed to cancel trip');
    }
  }

  Future<void> submitRating({
    required String tripId,
    required double rating,
    String comment = '',
  }) async {
    AppLogger.d('Calling submitRating', 'trip=$tripId rating=$rating');
    try {
      await _functions.httpsCallable('submitRating').call({
        'tripId': tripId,
        'rating': rating,
        'comment': comment,
      });
    } on FirebaseFunctionsException catch (e) {
      AppLogger.e('submitRating failed', '${e.code}: ${e.message}');
      throw ServerException(e.message ?? 'Failed to submit rating');
    }
  }

  Future<List<Map<String, dynamic>>> getNearbyDrivers({
    required LatLng location,
    double radiusKm = 15,
  }) async {
    AppLogger.d('Calling getNearbyDrivers');
    try {
      final result = await _functions
          .httpsCallable('getNearbyDrivers')
          .call({
        'lat': location.latitude,
        'lng': location.longitude,
        'radiusKm': radiusKm,
      });
      final drivers = result.data['drivers'] as List<dynamic>;
      return drivers.cast<Map<String, dynamic>>();
    } on FirebaseFunctionsException catch (e) {
      AppLogger.e('getNearbyDrivers failed', '${e.code}: ${e.message}');
      throw ServerException(e.message ?? 'Failed to get nearby drivers');
    }
  }
}
