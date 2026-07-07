abstract class RideRequest{
  final String id;
  final String userId;
  final String userName;
  final dynamic userPhoto;
  final dynamic userLocation;
  final dynamic destination;
  final dynamic destinationName;
  final dynamic distanceKm;
  final dynamic durationMin;
  final dynamic offeredPrice;
  final dynamic tripMode;
  final dynamic status;
  final dynamic createdAt;
  final dynamic acceptedBy;

  const RideRequest(
      {required this.id,
      required this.userId,
      required this.userName,
      this.userPhoto,
      this.userLocation,
      this.destination,
      this.destinationName,
      this.distanceKm,
      this.durationMin,
      this.offeredPrice,
      this.tripMode,
      this.status,
      this.createdAt, this.acceptedBy});

}
