import 'package:drift_app/features/trips/data/models/ride_active_trip_model.dart';
import 'package:drift_app/features/trips/domain/usecases/cancle_ride_request_usecase.dart';
import 'package:drift_app/features/trips/domain/usecases/tart_trip_search_usecase.dart';
import 'package:equatable/equatable.dart';

import '../../../../core/utils/safe_cubit.dart';
import '../../domain/usecases/watch_active_trip_usecase.dart';
import '../../domain/usecases/watch_ride_request_usecase.dart';

part 'trip_state.dart';

class TripCubit extends SafeCubit<TripState> {
  final StartTripSearchUseCase _startTripSearchUseCase;
  final CancelRideRequestUseCase _cancelRideRequestUseCase;
  final WatchRideRequestUseCase _watchRideRequestUseCase;
  final WatchActiveTripUseCase _watchActiveTripUseCase;

  TripCubit({
    required StartTripSearchUseCase startTripSearchUseCase,
    required CancelRideRequestUseCase cancelRideRequestUseCase,
    required WatchRideRequestUseCase watchRideRequestUseCase,
    required WatchActiveTripUseCase watchActiveTripUseCase,
  })  : _startTripSearchUseCase = startTripSearchUseCase,
        _cancelRideRequestUseCase = cancelRideRequestUseCase,
        _watchRideRequestUseCase = watchRideRequestUseCase,
        _watchActiveTripUseCase = watchActiveTripUseCase,
        super(const TripInitial());

  String? _currentRequestId;
  String? _currentTripId;
  String? _currentDriverId;

  String? get currentRequestId => _currentRequestId;
  String? get currentTripId => _currentTripId;

  Future<void> createRideRequest({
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
    emit(const TripLoading());

    final result = await _startTripSearchUseCase(
      userId: userId,
      userName: userName,
      userPhoto: userPhoto,
      userLat: userLat,
      userLng: userLng,
      destLat: destLat,
      destLng: destLng,
      destinationName: destinationName,
      distanceKm: distanceKm,
      durationMin: durationMin,
      offeredPrice: offeredPrice,
      tripMode: tripMode,
    );

    result.fold(
      (failure) => emit(TripError(failure.message)),
      (requestId) {
        _currentRequestId = requestId;
        _currentTripId = null;
        _currentDriverId = null;
        emit(TripSearching(requestId: requestId));
        _listenToRequest(requestId);
      },
    );
  }

  void _listenToRequest(String requestId) {
    listenTo<dynamic>(
      'active_trip',
      _watchRideRequestUseCase(requestId),
      (result) {
        result.fold(
          (failure) => emit(TripError(failure.message)),
          (model) {
            if (model == null) return;

            switch (model.status) {
              case 'pending':
                emit(TripSearching(requestId: requestId));
                break;
              case 'accepted':
              case 'driverEnRoute':
                _currentTripId = model.id;
                _currentDriverId = model.driverId;
                if (model.hasDriver) {
                  cancelSubscription('active_trip');
                  _listenToTripStream(model.id, requestId);
                }
                emit(TripDriverAccepted(trip: model));
                break;
              case 'cancelled':
                _currentRequestId = null;
                _currentTripId = null;
                _currentDriverId = null;
                emit(const TripCancelled());
                break;
              default:
                _currentTripId = model.id;
                _currentDriverId = model.driverId;
                emit(TripDriverAccepted(trip: model));
            }
          },
        );
      },
    );
  }

  void _listenToTripStream(String tripId, String requestId) {
    _currentTripId = tripId;
    listenTo<dynamic>(
      'active_trip',
      _watchActiveTripUseCase(tripId),
      (result) {
        result.fold(
          (failure) => emit(TripError(failure.message)),
          (model) {
            if (model == null) return;
            _currentTripId = model.id;
            _currentDriverId = model.driverId;
            switch (model.status) {
              case 'driverEnRoute':
              case 'accepted':
                emit(TripDriverAccepted(trip: model));
                break;
              case 'arrived':
                emit(TripDriverArrived(trip: model));
                break;
              case 'inProgress':
                emit(TripInProgress(trip: model));
                break;
              case 'completed':
                _currentRequestId = null;
                _currentTripId = null;
                _currentDriverId = null;
                cancelSubscription('active_trip');
                emit(TripCompleted(trip: model));
                break;
              case 'cancelled':
                _currentRequestId = null;
                _currentTripId = null;
                _currentDriverId = null;
                cancelSubscription('active_trip');
                emit(const TripCancelled());
                break;
            }
          },
        );
      },
    );
  }

  Future<void> cancelRequest() async {
    final requestId = _currentRequestId;
    if (requestId == null) return;

    final tripId = _currentTripId;
    final driverId = _currentDriverId;

    cancelSubscription('active_trip');
    final result = await _cancelRideRequestUseCase(
      requestId,
      tripId: tripId,
      driverId: driverId,
    );
    result.fold(
      (failure) => emit(TripError(failure.message)),
      (_) {
        _currentRequestId = null;
        _currentTripId = null;
        _currentDriverId = null;
        emit(const TripCancelled());
      },
    );
  }

  void resumeListening(String userId) {
    listenTo<dynamic>(
      'active_trip',
      _watchActiveTripUseCase(userId),
      (result) {
        result.fold(
          (failure) {},
          (model) {
            if (model == null) return;
            _currentRequestId = model.requestId;
            _currentTripId = model.id;
            _currentDriverId = model.driverId;
            switch (model.status) {
              case 'driverEnRoute':
              case 'accepted':
                emit(TripDriverAccepted(trip: model));
                break;
              case 'arrived':
                emit(TripDriverArrived(trip: model));
                break;
              case 'inProgress':
                emit(TripInProgress(trip: model));
                break;
              case 'completed':
                emit(TripCompleted(trip: model));
                break;
            }
          },
        );
      },
    );
  }

  void reset() {
    cancelSubscription('active_trip');
    _currentRequestId = null;
    _currentTripId = null;
    _currentDriverId = null;
    emit(const TripInitial());
  }
}