import 'package:cloud_firestore/cloud_firestore.dart';

class RatingService {
  RatingService._();
  static final RatingService instance = RatingService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Rider rates the driver after a completed trip.
  /// Guarded by a Firestore transaction so the same trip can never be
  /// rated twice, even under concurrent taps or app restarts.
  Future<void> submitDriverRating({
    required String tripId,
    required String driverId,
    required double rating,
  }) async {
    final tripRef = _db.collection('trips').doc(tripId);
    final driverRef = _db.collection('drivers').doc(driverId);

    await _db.runTransaction((tx) async {
      final tripSnap = await tx.get(tripRef);
      if (!tripSnap.exists) throw Exception('Trip not found');
      final alreadyRated =
          tripSnap.data()?['driverRatingSubmitted'] as bool? ?? false;
      if (alreadyRated) throw Exception('Driver already rated for this trip');

      final driverSnap = await tx.get(driverRef);
      final currentRating =
          (driverSnap.data()?['rating'] as num?)?.toDouble() ?? 5.0;
      final currentCount =
          (driverSnap.data()?['ratingCount'] as num?)?.toInt() ?? 0;

      final newCount = currentCount + 1;
      final newAverage =
          ((currentRating * currentCount) + rating) / newCount;

      tx.update(tripRef, {
        'driverRatingByRider': rating,
        'driverRatingSubmitted': true,
      });

      tx.set(
        driverRef,
        {
          'rating': newAverage,
          'ratingCount': newCount,
        },
        SetOptions(merge: true),
      );
    });
  }
}