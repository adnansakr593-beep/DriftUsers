// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:drift_app/features/trips/data/models/ride_active_trip_model.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import '../../../../core/config/app_config.dart';
// import '../../../../core/error/exceptions.dart';
// import '../../../../core/logging/app_logger.dart';
// import '../models/ride_request_model.dart';

// abstract class TripsDataSource {
//   Future<String> createRideRequest(RideRequestModel request);
//   Future<void> cancelRideRequest(String requestId);
//   Stream<RiderActiveTripModel?> watchRideRequest(String requestId);
//   Stream<RiderActiveTripModel?> watchTripDoc(String tripId);
//   Stream<RiderActiveTripModel?> watchActiveTrip(String userId);
// }

// class TripsDataSourceImpl implements TripsDataSource {
//   final FirebaseFirestore _firestore;
//   final FirebaseAuth _auth;

//   TripsDataSourceImpl({
//     required FirebaseFirestore firestore,
//     required FirebaseAuth auth,
//   })  : _firestore = firestore,
//         _auth = auth;

//   @override
//   Future<String> createRideRequest(RideRequestModel request) async {
//     print("createRideRequest called");
//     final user = _auth.currentUser;
//     if (user == null) {
//       throw const AuthException(
//           code: 'unauthenticated', message: 'Not signed in');
//     }
//     try {
//       print("before firestore");
//       final docRef =
//           await _firestore.collection(AppConfig.rideRequestsCollection).add({
//         'userId': user.uid,
//         'userName': request.userName,
//         'userPhoto': request.userPhoto,
//         'userLocation': GeoPoint(
//           request.userLocation.latitude,
//           request.userLocation.longitude,
//         ),
//         'destination': GeoPoint(
//           request.destination.latitude,
//           request.destination.longitude,
//         ),
//         'destinationName': request.destinationName,
//         'distanceKm': request.distanceKm,
//         'durationMin': request.durationMin,
//         'offeredPrice': request.offeredPrice,
//         'tripMode': request.tripMode,
//         'status': 'pending',
//         'acceptedBy': null,
//         'rejectedBy': <String>[],
//         'createdAt': FieldValue.serverTimestamp(),
//       });
//       AppLogger.i('Ride request created', docRef.id);
//       print("after firestore");
//       return docRef.id;
//     } catch (e) {
//       AppLogger.e('createRideRequest error', e);
//       throw ServerException(e.toString());
//     }
    
//   }

//   @override
//   Future<void> cancelRideRequest(String requestId) async {
//     try {
//       await _firestore
//           .collection(AppConfig.rideRequestsCollection)
//           .doc(requestId)
//           .update({'status': 'cancelled'});
//     } catch (e) {
//       throw ServerException(e.toString());
//     }
//   }

//   @override
//   Stream<RiderActiveTripModel?> watchRideRequest(String requestId) {
//     // IMPORTANT: this stream stays subscribed to the ride_requests/{id}
//     // document for the entire lifetime of the "accepted" state. It only
//     // ever hands the caller a model whose `id` points at a real trip
//     // document once that trip document has actually been observed —
//     // never a one-shot query result that might race the Firestore
//     // transaction which creates the trip. This prevents the rider from
//     // getting permanently stuck if the trip document has not yet
//     // propagated at the exact moment the ride_request status flips to
//     // 'accepted'.
//     return _firestore
//         .collection(AppConfig.rideRequestsCollection)
//         .doc(requestId)
//         .snapshots()
//         .asyncExpand<RiderActiveTripModel?>((snap) {
//       if (!snap.exists || snap.data() == null) {
//         return Stream<RiderActiveTripModel?>.value(null);
//       }

//       final data = snap.data()!;
//       final status = data['status'] as String? ?? '';

//       if (status == 'accepted' || status == 'driverEnRoute') {
//         // Live-listen (not a one-shot get) on the linked trip document so
//         // that as soon as the trip write from the acceptance transaction
//         // becomes visible, this stream automatically re-emits with the
//         // correct trip id and full driver info — no matter how the two
//         // writes propagate relative to each other.
//         return _firestore
//             .collection(AppConfig.tripsCollection)
//             .where('requestId', isEqualTo: requestId)
//             .limit(1)
//             .snapshots()
//             .map<RiderActiveTripModel?>((tripsSnap) {
//           if (tripsSnap.docs.isEmpty) {
//             // Trip document hasn't propagated yet — keep the rider in an
//             // "accepted, waiting for trip details" holding state without
//             // losing the ride_request id.
//             return RiderActiveTripModel.fromRequest(snap.id, data);
//           }
//           return RiderActiveTripModel.fromTrip(
//             tripsSnap.docs.first.id,
//             tripsSnap.docs.first.data(),
//           );
//         });
//       }

//       return Stream<RiderActiveTripModel?>.value(
//         RiderActiveTripModel.fromRequest(snap.id, data),
//       );
//     });
//   }

//   @override
//   Stream<RiderActiveTripModel?> watchTripDoc(String tripId) {
//     return _firestore
//         .collection(AppConfig.tripsCollection)
//         .doc(tripId)
//         .snapshots()
//         .map((snap) {
//       if (!snap.exists || snap.data() == null) return null;
//       return RiderActiveTripModel.fromTrip(snap.id, snap.data()!);
//     });
//   }

//   @override
//   Stream<RiderActiveTripModel?> watchActiveTrip(String userId) {
//     return _firestore
//         .collection(AppConfig.tripsCollection)
//         .where('userId', isEqualTo: userId)
//         .where('status', whereNotIn: ['completed', 'cancelled'])
//         .orderBy('status')
//         .orderBy('createdAt', descending: true)
//         .limit(1)
//         .snapshots()
//         .map((snap) {
//       if (snap.docs.isEmpty) return null;
//       return RiderActiveTripModel.fromTrip(
//           snap.docs.first.id, snap.docs.first.data());
//     });
//   }
// }

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift_app/features/trips/data/models/ride_active_trip_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/logging/app_logger.dart';
import '../models/ride_request_model.dart';

abstract class TripsDataSource {
  Future<String> createRideRequest(RideRequestModel request);
  Future<void> cancelRideRequest(String requestId);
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
  Future<void> cancelRideRequest(String requestId) async {
    try {
      await _firestore
          .collection(AppConfig.rideRequestsCollection)
          .doc(requestId)
          .update({'status': 'cancelled'});
    } catch (e) {
      throw ServerException(e.toString());
    }
  }

  @override
  Stream<RiderActiveTripModel?> watchRideRequest(String requestId) {
    // IMPORTANT: this stream stays subscribed to the ride_requests/{id}
    // document for the entire lifetime of the "accepted" state. It only
    // ever hands the caller a model whose `id` points at a real trip
    // document once that trip document has actually been observed —
    // never a one-shot query result that might race the Firestore
    // transaction which creates the trip. This prevents the rider from
    // getting permanently stuck if the trip document has not yet
    // propagated at the exact moment the ride_request status flips to
    // 'accepted'.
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
        // Live-listen (not a one-shot get) on the linked trip document so
        // that as soon as the trip write from the acceptance transaction
        // becomes visible, this stream automatically re-emits with the
        // correct trip id and full driver info — no matter how the two
        // writes propagate relative to each other.
        return _firestore
            .collection(AppConfig.tripsCollection)
            .where('requestId', isEqualTo: requestId)
            .limit(1)
            .snapshots()
            .map<RiderActiveTripModel?>((tripsSnap) {
          if (tripsSnap.docs.isEmpty) {
            // Trip document hasn't propagated yet — keep the rider in an
            // "accepted, waiting for trip details" holding state without
            // losing the ride_request id.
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