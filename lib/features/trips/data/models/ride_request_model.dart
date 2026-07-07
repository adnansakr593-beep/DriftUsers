import 'package:latlong2/latlong.dart';

class RideRequestModel {
  final String id;
  final String userId;
  final String userName;
  final String? userPhoto;
  final LatLng userLocation;
  final LatLng destination;
  final String destinationName;
  final double distanceKm;
  final double durationMin;
  final double offeredPrice;
  final String tripMode;
  final String status;
  final DateTime createdAt;

  const RideRequestModel({
    required this.id,
    required this.userId,
    required this.userName,
    this.userPhoto,
    required this.userLocation,
    required this.destination,
    required this.destinationName,
    required this.distanceKm,
    required this.durationMin,
    required this.offeredPrice,
    required this.tripMode,
    required this.status,
    required this.createdAt,
  });
}