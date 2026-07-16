// import 'package:cloud_firestore/cloud_firestore.dart';

// class RatingService {
//   RatingService._();
//   static final RatingService instance = RatingService._();

//   final FirebaseFirestore _db = FirebaseFirestore.instance;

//   /// Rider rates the driver after a completed trip.
//   /// Guarded by a Firestore transaction so the same trip can never be
//   /// rated twice, even under concurrent taps or app restarts.
//   Future<void> submitDriverRating({
//     required String tripId,
//     required String driverId,
//     required double rating,
//   }) async {
//     final tripRef = _db.collection('trips').doc(tripId);
//     final driverRef = _db.collection('drivers').doc(driverId);

//     await _db.runTransaction((tx) async {
//       final tripSnap = await tx.get(tripRef);
//       if (!tripSnap.exists) throw Exception('Trip not found');
//       final alreadyRated =
//           tripSnap.data()?['driverRatingSubmitted'] as bool? ?? false;
//       if (alreadyRated) throw Exception('Driver already rated for this trip');

//       final driverSnap = await tx.get(driverRef);
//       final currentRating =
//           (driverSnap.data()?['rating'] as num?)?.toDouble() ?? 5.0;
//       final currentCount =
//           (driverSnap.data()?['ratingCount'] as num?)?.toInt() ?? 0;

//       final newCount = currentCount + 1;
//       final newAverage = ((currentRating * currentCount) + rating) / newCount;

//       tx.update(tripRef, {
//         'driverRatingByRider': rating,
//         'driverRatingSubmitted': true,
//       });

//       tx.set(
//         driverRef,
//         {
//           'rating': newAverage,
//           'ratingCount': newCount,
//         },
//         SetOptions(merge: true),
//       );
//     });
//   }
// }

import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/logging/app_logger.dart';

class RatingService {
  RatingService._();
  static final RatingService instance = RatingService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Rider rates the driver after a completed trip.
  ///
  /// Guarded by a Firestore transaction so the same trip can never be
  /// rated twice, even under concurrent taps, app restarts, or retries.
  /// All reads happen before any writes (required for Firestore
  /// transactions). Throws a descriptive exception on any failure so the
  /// caller can surface it and let the rider retry instead of silently
  /// losing the rating.
  Future<void> submitDriverRating({
    required String tripId,
    required String driverId,
    required double rating,
  }) async {
    if (tripId.isEmpty) {
      throw ArgumentError('submitDriverRating: tripId is empty');
    }
    if (driverId.isEmpty) {
      throw ArgumentError('submitDriverRating: driverId is empty');
    }
    if (rating < 1 || rating > 5) {
      throw ArgumentError(
          'submitDriverRating: rating out of range ($rating)');
    }

    final tripRef = _db.collection('trips').doc(tripId);
    final driverRef = _db.collection('drivers').doc(driverId);

    AppLogger.i(
      'submitDriverRating: starting',
      'tripId=$tripId driverId=$driverId rating=$rating',
    );

    try {
      await _db.runTransaction((tx) async {
        // ── All reads first ────────────────────────────────────────
        final tripSnap = await tx.get(tripRef);
        if (!tripSnap.exists) {
          throw StateError('Trip $tripId not found');
        }

        final tripData = tripSnap.data()!;

        final tripStatus = tripData['status'] as String?;
        if (tripStatus != 'completed') {
          throw StateError(
              'Cannot rate driver before trip is completed (status=$tripStatus)');
        }

        final alreadyRated =
            tripData['driverRatingSubmitted'] as bool? ?? false;
        if (alreadyRated) {
          throw StateError('Driver already rated for trip $tripId');
        }

        final driverSnap = await tx.get(driverRef);
        if (!driverSnap.exists) {
          // Never merge-create a driver doc here — that would hide a
          // wrong/stale driverId behind an apparently successful write.
          throw StateError(
              'Driver $driverId not found — aborting rating write');
        }

        final currentRating =
            (driverSnap.data()?['rating'] as num?)?.toDouble() ?? 5.0;
        final currentCount =
            (driverSnap.data()?['ratingCount'] as num?)?.toInt() ?? 0;

        final newCount = currentCount + 1;
        final newAverage =
            ((currentRating * currentCount) + rating) / newCount;

        // ── Then all writes ─────────────────────────────────────────
        tx.update(tripRef, {
          'driverRatingByRider': rating,
          'driverRatingSubmitted': true,
        });

        tx.update(driverRef, {
          'rating': newAverage,
          'ratingCount': newCount,
        });
      });

      AppLogger.i(
        'submitDriverRating: success',
        'tripId=$tripId driverId=$driverId rating=$rating',
      );
    } catch (e, st) {
      AppLogger.e(
        'submitDriverRating: FAILED tripId=$tripId driverId=$driverId rating=$rating',
        e,
        st,
      );
      rethrow;
    }
  }
}