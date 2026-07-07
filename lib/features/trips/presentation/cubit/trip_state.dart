part of 'trip_cubit.dart';

abstract class TripState extends Equatable {
  const TripState();
  @override
  List<Object?> get props => [];
}

class TripInitial extends TripState {
  const TripInitial();
}

class TripLoading extends TripState {
  const TripLoading();
}

class TripSearching extends TripState {
  final String requestId;
  const TripSearching({required this.requestId});
  @override
  List<Object?> get props => [requestId];
}

class TripDriverAccepted extends TripState {
  final RiderActiveTripModel trip;
  const TripDriverAccepted({required this.trip});
  @override
  List<Object?> get props => [trip.id, trip.status, trip.driverLocation];
}

class TripDriverArrived extends TripState {
  final RiderActiveTripModel trip;
  const TripDriverArrived({required this.trip});
  @override
  List<Object?> get props => [trip.id, trip.status];
}

class TripInProgress extends TripState {
  final RiderActiveTripModel trip;
  const TripInProgress({required this.trip});
  @override
  List<Object?> get props => [trip.id, trip.status];
}

class TripCompleted extends TripState {
  final RiderActiveTripModel trip;
  const TripCompleted({required this.trip});
  @override
  List<Object?> get props => [trip.id];
}

class TripCancelled extends TripState {
  const TripCancelled();
}

class TripError extends TripState {
  final String message;
  const TripError(this.message);
  @override
  List<Object?> get props => [message];
}