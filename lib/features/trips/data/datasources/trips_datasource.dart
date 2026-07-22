import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift_app/features/trips/data/models/ride_active_trip_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/logging/app_logger.dart';
import '../models/ride_request_model.dart';

abstract class TripsDataSource {
  Future<String> createRideRequest(RideRequestModel request);
  Future<void> cancelRideRequest(
    String requestId, {
    String? tripId,
    String? driverId,
  });
  Stream<RiderActiveTripModel?> watchRideRequest(String requestId);
  Stream<RiderActiveTripModel?> watchTripDoc(String tripId);
  Stream<RiderActiveTripModel?> watchActiveTrip(String userId);
  Stream<List<RiderActiveTripModel>> watchTripHistory(String userId);
}

class TripsDataSourceImpl implements TripsDataSource {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  TripsDataSourceImpl({
    required FirebaseFirestore firestore,
    required FirebaseAuth auth,
  })  : _firestore = firestore,
        _auth = auth;

  @override
  Future<String> createRideRequest(RideRequestModel request) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AuthException(
          code: 'unauthenticated', message: 'Not signed in');
    }
    try {
      final docRef =
          await _firestore.collection(AppConfig.rideRequestsCollection).add({
        'userId': user.uid,
        'userName': request.userName,
        'userPhoto': request.userPhoto,
        'userLocation': GeoPoint(
          request.userLocation.latitude,
          request.userLocation.longitude,
        ),
        'destination': GeoPoint(
          request.destination.latitude,
          request.destination.longitude,
        ),
        'destinationName': request.destinationName,
        'distanceKm': request.distanceKm,
        'durationMin': request.durationMin,
        'offeredPrice': request.offeredPrice,
        'tripMode': request.tripMode,
        'status': 'pending',
        'acceptedBy': null,
        'rejectedBy': <String>[],
        'createdAt': FieldValue.serverTimestamp(),
      });
      AppLogger.i('Ride request created', docRef.id);
      return docRef.id;
    } catch (e) {
      AppLogger.e('createRideRequest error', e);
      throw ServerException(e.toString());
    }
  }

  @override
  Future<void> cancelRideRequest(
    String requestId, {
    String? tripId,
    String? driverId,
  }) async {
    try {
      final batch = _firestore.batch();

      batch.update(
        _firestore
            .collection(AppConfig.rideRequestsCollection)
            .doc(requestId),
        {'status': 'cancelled', 'acceptedBy': null},
      );

      if (tripId != null && tripId.isNotEmpty) {
        batch.update(
          _firestore.collection(AppConfig.tripsCollection).doc(tripId),
          {'status': 'cancelled'},
        );

        if (driverId != null && driverId.isNotEmpty) {
          batch.update(
            _firestore.collection(AppConfig.driversCollection).doc(driverId),
            {'isAvailable': true},
          );
        }
      }

      await batch.commit();
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Stream<RiderActiveTripModel?> watchRideRequest(String requestId) {

    return _firestore
        .collection(AppConfig.rideRequestsCollection)
        .doc(requestId)
        .snapshots()
        .asyncExpand<RiderActiveTripModel?>((snap) {
      if (!snap.exists || snap.data() == null) {
        return Stream<RiderActiveTripModel?>.value(null);
      }

      final data = snap.data()!;
      final status = data['status'] as String? ?? '';

      if (status == 'accepted' || status == 'driverEnRoute') {
        return _firestore
            .collection(AppConfig.tripsCollection)
            .where('requestId', isEqualTo: requestId)
            .limit(1)
            .snapshots()
            .map<RiderActiveTripModel?>((tripsSnap) {
          if (tripsSnap.docs.isEmpty) {

            return RiderActiveTripModel.fromRequest(snap.id, data);
          }
          return RiderActiveTripModel.fromTrip(
            tripsSnap.docs.first.id,
            tripsSnap.docs.first.data(),
          );
        });
      }

      return Stream<RiderActiveTripModel?>.value(
        RiderActiveTripModel.fromRequest(snap.id, data),
      );
    });
  }

  @override
  Stream<RiderActiveTripModel?> watchTripDoc(String tripId) {
    return _firestore
        .collection(AppConfig.tripsCollection)
        .doc(tripId)
        .snapshots()
        .map((snap) {
      if (!snap.exists || snap.data() == null) return null;
      return RiderActiveTripModel.fromTrip(snap.id, snap.data()!);
    });
  }

  @override
  Stream<RiderActiveTripModel?> watchActiveTrip(String userId) {
    return _firestore
        .collection(AppConfig.tripsCollection)
        .where('userId', isEqualTo: userId)
        .where('status', whereNotIn: ['completed', 'cancelled'])
        .orderBy('status')
        .orderBy('createdAt', descending: true)
        .limit(1)
        .snapshots()
        .map((snap) {
      if (snap.docs.isEmpty) return null;
      return RiderActiveTripModel.fromTrip(
          snap.docs.first.id, snap.docs.first.data());
    });
  }

  @override
  Stream<List<RiderActiveTripModel>> watchTripHistory(String userId) {
    return _firestore
        .collection(AppConfig.tripsCollection)
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) {
      return snap.docs
          .map((d) => RiderActiveTripModel.fromTrip(d.id, d.data()))
          .where((t) => t.status == 'completed' || t.status == 'cancelled')
          .toList();
    });
  }
}