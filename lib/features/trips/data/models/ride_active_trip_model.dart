// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:latlong2/latlong.dart';

// class RiderActiveTripModel {
//   final String id;
//   final String requestId;
//   final String status;
//   final String tripMode;
//   final double offeredPrice;
//   final String destinationName;
//   final LatLng? destination;
//   final LatLng? userLocation;
//   final LatLng? driverLocation;

//   // Driver info (populated after acceptance)
//   final String? driverId;
//   final String? driverName;
//   final String? driverPhoto;
//   final String? vehicleModel;
//   final String? vehiclePlate;
//   final double driverRating;
//   final double durationMin;
//   final double distanceKm;
//   final DateTime? createdAt;

//   const RiderActiveTripModel({
//     required this.id,
//     required this.requestId,
//     required this.status,
//     required this.tripMode,
//     required this.offeredPrice,
//     required this.destinationName,
//     this.destination,
//     this.userLocation,
//     this.driverLocation,
//     this.driverId,
//     this.driverName,
//     this.driverPhoto,
//     this.vehicleModel,
//     this.vehiclePlate,
//     this.driverRating = 5.0,
//     this.durationMin = 0,
//     this.distanceKm = 0,
//     this.createdAt,
//   });

//   bool get hasDriver => driverId != null && driverId!.isNotEmpty;

//   String get statusLabel => switch (status) {
//         'pending' => 'Searching for driver...',
//         'accepted' || 'driverEnRoute' => 'Driver is on the way',
//         'arrived' => 'Driver has arrived',
//         'inProgress' => 'Trip in progress',
//         'completed' => 'Trip completed',
//         'cancelled' => 'Cancelled',
//         _ => status,
//       };

//   /// Live ETA in whole minutes from the driver's current position to
//   /// whichever point matters for the current phase: the rider's pickup
//   /// point while en route/arrived, or the destination once in progress.
//   /// Recomputed on every location update pushed through the trip stream.
//   static const double _assumedAvgSpeedKmh = 30.0;

//   int? get etaMinutes {
//     if (driverLocation == null) return null;
//     final target = status == 'inProgress' ? destination : userLocation;
//     if (target == null) return null;
//     const calc = Distance();
//     final km = calc.as(LengthUnit.Kilometer, driverLocation!, target);
//     final minutes = (km / _assumedAvgSpeedKmh) * 60;
//     return minutes.ceil().clamp(0, 999);
//   }

//   double? get remainingDistanceKm {
//     if (driverLocation == null) return null;
//     final target = status == 'inProgress' ? destination : userLocation;
//     if (target == null) return null;
//     const calc = Distance();
//     return calc.as(LengthUnit.Kilometer, driverLocation!, target);
//   }

//   /// Built from a ride_requests document (before acceptance)
//   factory RiderActiveTripModel.fromRequest(
//       String id, Map<String, dynamic> data) {
//     final userGeo = data['userLocation'] as GeoPoint?;
//     final destGeo = data['destination'] as GeoPoint?;
//     final ts = data['createdAt'] as Timestamp?;

//     return RiderActiveTripModel(
//       id: id,
//       requestId: id,
//       status: data['status'] as String? ?? 'pending',
//       tripMode: data['tripMode'] as String? ?? 'ride',
//       offeredPrice: (data['offeredPrice'] as num?)?.toDouble() ?? 0,
//       destinationName: data['destinationName'] as String? ?? '',
//       distanceKm: (data['distanceKm'] as num?)?.toDouble() ?? 0,
//       durationMin: (data['durationMin'] as num?)?.toDouble() ?? 0,
//       userLocation: userGeo != null
//           ? LatLng(userGeo.latitude, userGeo.longitude)
//           : null,
//       destination: destGeo != null
//           ? LatLng(destGeo.latitude, destGeo.longitude)
//           : null,
//       createdAt: ts?.toDate(),
//     );
//   }

//   /// Built from a trips document (after acceptance)
//   factory RiderActiveTripModel.fromTrip(
//       String tripId, Map<String, dynamic> data) {
//     final originGeo = data['originLocation'] as GeoPoint?;
//     final destGeo = data['destination'] as GeoPoint?;
//     final driverGeo = data['driverLocation'] as GeoPoint?;
//     final ts = data['createdAt'] as Timestamp?;

//     return RiderActiveTripModel(
//       id: tripId,
//       requestId: data['requestId'] as String? ?? '',
//       status: data['status'] as String? ?? 'driverEnRoute',
//       tripMode: data['tripMode'] as String? ?? 'ride',
//       offeredPrice: (data['offeredPrice'] as num?)?.toDouble() ?? 0,
//       destinationName: data['destinationName'] as String? ?? '',
//       distanceKm: 0,
//       durationMin: 0,
//       userLocation: originGeo != null
//           ? LatLng(originGeo.latitude, originGeo.longitude)
//           : null,
//       destination: destGeo != null
//           ? LatLng(destGeo.latitude, destGeo.longitude)
//           : null,
//       driverLocation: driverGeo != null
//           ? LatLng(driverGeo.latitude, driverGeo.longitude)
//           : null,
//       driverId: data['driverId'] as String?,
//       driverName: data['driverName'] as String?,
//       driverPhoto: data['driverPhoto'] as String?,
//       vehicleModel: data['vehicleModel'] as String?,
//       vehiclePlate: data['vehiclePlate'] as String?,
//       driverRating:
//           (data['driverRating'] as num?)?.toDouble() ?? 5.0,
//       createdAt: ts?.toDate(),
//     );
//   }
// }

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:latlong2/latlong.dart';

class RiderActiveTripModel {
  final String id;
  final String requestId;
  final String status;
  final String tripMode;
  final double offeredPrice;
  final String destinationName;
  final LatLng? destination;
  final LatLng? userLocation;
  final LatLng? driverLocation;

  // Driver info (populated after acceptance)
  final String? driverId;
  final String? driverName;
  final String? driverPhoto;
  final String? vehicleModel;
  final String? vehiclePlate;
  final double driverRating;
  final double durationMin;
  final double distanceKm;
  final double? driverRatingByRider;
  final bool driverRatingSubmitted;
  final DateTime? createdAt;
  final DateTime? completedAt;

  const RiderActiveTripModel({
    required this.id,
    required this.requestId,
    required this.status,
    required this.tripMode,
    required this.offeredPrice,
    required this.destinationName,
    this.destination,
    this.userLocation,
    this.driverLocation,
    this.driverId,
    this.driverName,
    this.driverPhoto,
    this.vehicleModel,
    this.vehiclePlate,
    this.driverRating = 5.0,
    this.durationMin = 0,
    this.distanceKm = 0,
    this.driverRatingByRider,
    this.driverRatingSubmitted = false,
    this.createdAt,
    this.completedAt,
  });

  bool get hasDriver => driverId != null && driverId!.isNotEmpty;

  String get statusLabel => switch (status) {
        'pending' => 'Searching for driver...',
        'accepted' || 'driverEnRoute' => 'Driver is on the way',
        'arrived' => 'Driver has arrived',
        'inProgress' => 'Trip in progress',
        'completed' => 'Trip completed',
        'cancelled' => 'Cancelled',
        _ => status,
      };

  /// Live ETA in whole minutes from the driver's current position to
  /// whichever point matters for the current phase: the rider's pickup
  /// point while en route/arrived, or the destination once in progress.
  /// Recomputed on every location update pushed through the trip stream.
  static const double _assumedAvgSpeedKmh = 30.0;

  int? get etaMinutes {
    if (driverLocation == null) return null;
    final target = status == 'inProgress' ? destination : userLocation;
    if (target == null) return null;
    const calc = Distance();
    final km = calc.as(LengthUnit.Kilometer, driverLocation!, target);
    final minutes = (km / _assumedAvgSpeedKmh) * 60;
    return minutes.ceil().clamp(0, 999);
  }

  double? get remainingDistanceKm {
    if (driverLocation == null) return null;
    final target = status == 'inProgress' ? destination : userLocation;
    if (target == null) return null;
    const calc = Distance();
    return calc.as(LengthUnit.Kilometer, driverLocation!, target);
  }

  /// Built from a ride_requests document (before acceptance)
  factory RiderActiveTripModel.fromRequest(
      String id, Map<String, dynamic> data) {
    final userGeo = data['userLocation'] as GeoPoint?;
    final destGeo = data['destination'] as GeoPoint?;
    final ts = data['createdAt'] as Timestamp?;

    return RiderActiveTripModel(
      id: id,
      requestId: id,
      status: data['status'] as String? ?? 'pending',
      tripMode: data['tripMode'] as String? ?? 'ride',
      offeredPrice: (data['offeredPrice'] as num?)?.toDouble() ?? 0,
      destinationName: data['destinationName'] as String? ?? '',
      distanceKm: (data['distanceKm'] as num?)?.toDouble() ?? 0,
      durationMin: (data['durationMin'] as num?)?.toDouble() ?? 0,
      userLocation: userGeo != null
          ? LatLng(userGeo.latitude, userGeo.longitude)
          : null,
      destination: destGeo != null
          ? LatLng(destGeo.latitude, destGeo.longitude)
          : null,
      createdAt: ts?.toDate(),
    );
  }

  /// Built from a trips document (after acceptance, and for trip history)
  factory RiderActiveTripModel.fromTrip(
      String tripId, Map<String, dynamic> data) {
    final originGeo = data['originLocation'] as GeoPoint?;
    final destGeo = data['destination'] as GeoPoint?;
    final driverGeo = data['driverLocation'] as GeoPoint?;
    final ts = data['createdAt'] as Timestamp?;
    final completedTs = data['completedAt'] as Timestamp?;

    return RiderActiveTripModel(
      id: tripId,
      requestId: data['requestId'] as String? ?? '',
      status: data['status'] as String? ?? 'driverEnRoute',
      tripMode: data['tripMode'] as String? ?? 'ride',
      offeredPrice: (data['offeredPrice'] as num?)?.toDouble() ?? 0,
      destinationName: data['destinationName'] as String? ?? '',
      distanceKm: (data['distanceKm'] as num?)?.toDouble() ?? 0,
      durationMin: (data['durationMin'] as num?)?.toDouble() ?? 0,
      userLocation: originGeo != null
          ? LatLng(originGeo.latitude, originGeo.longitude)
          : null,
      destination: destGeo != null
          ? LatLng(destGeo.latitude, destGeo.longitude)
          : null,
      driverLocation: driverGeo != null
          ? LatLng(driverGeo.latitude, driverGeo.longitude)
          : null,
      driverId: data['driverId'] as String?,
      driverName: data['driverName'] as String?,
      driverPhoto: data['driverPhoto'] as String?,
      vehicleModel: data['vehicleModel'] as String?,
      vehiclePlate: data['vehiclePlate'] as String?,
      driverRating:
          (data['driverRating'] as num?)?.toDouble() ?? 5.0,
      driverRatingByRider:
          (data['driverRatingByRider'] as num?)?.toDouble(),
      driverRatingSubmitted:
          data['driverRatingSubmitted'] as bool? ?? false,
      createdAt: ts?.toDate(),
      completedAt: completedTs?.toDate(),
    );
  }
}