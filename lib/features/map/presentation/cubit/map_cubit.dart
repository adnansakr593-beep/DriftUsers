import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/utils/safe_cubit.dart';
import '../../../../shared/services/location_service.dart';
import '../../domain/entities/place_suggestion.dart';
import '../../domain/entities/route_result.dart';
import '../../domain/usecases/get_route_usecase.dart';
import '../../domain/usecases/search_places_usecase.dart';

part 'map_state.dart';

class MapCubit extends SafeCubit<MapState> {
  final SearchPlacesUseCase _searchPlacesUseCase;
  final GetRouteUseCase _getRouteUseCase;
  final LocationService _locationService;

  Timer? _searchDebounce;
  Timer? _locationDebounce;

  MapCubit({
    required SearchPlacesUseCase searchPlacesUseCase,
    required GetRouteUseCase getRouteUseCase,
    required LocationService locationService,
  })  : _searchPlacesUseCase = searchPlacesUseCase,
        _getRouteUseCase = getRouteUseCase,
        _locationService = locationService,
        super(const MapState());

  Future<void> initLocation() async {
    emit(state.copyWith(locationStatus: MapLocationStatus.loading));
    try {
      final location = await _locationService.getCurrentLocation();
      emit(state.copyWith(
        myLocation: location,
        locationStatus: MapLocationStatus.ready,
      ));
      _startLocationStream();
    } catch (e) {
      emit(state.copyWith(
        locationStatus: MapLocationStatus.error,
        locationError: e.toString(),
      ));
    }
  }

  void _startLocationStream() {
    listenTo<LatLng>(
      'location',
      _locationService.getLocationStream(),
      (location) {
        _locationDebounce?.cancel();
        _locationDebounce = Timer(const Duration(milliseconds: 800), () {
          emit(state.copyWith(
            myLocation: location,
            locationStatus: MapLocationStatus.ready,
          ));
        });
      },
    );
  }

  void onSearchChanged(String query) {
    _searchDebounce?.cancel();
    if (query.trim().length < 2) {
      emit(state.copyWith(suggestions: [], isSearching: false));
      return;
    }
    emit(state.copyWith(isSearching: true));
    _searchDebounce = Timer(const Duration(milliseconds: 420), () {
      _performSearch(query.trim());
    });
  }

  Future<void> _performSearch(String query) async {
    final result = await _searchPlacesUseCase(query);
    result.fold(
      (failure) => emit(state.copyWith(suggestions: [], isSearching: false)),
      (suggestions) =>
          emit(state.copyWith(suggestions: suggestions, isSearching: false)),
    );
  }

  void selectSuggestion(PlaceSuggestion place) {
    emit(state.copyWith(
      suggestions: [],
      isSearching: false,
      destination: LatLng(place.lat, place.lng),
      destinationName: place.shortName,
    ));
    getRoute(
      destination: LatLng(place.lat, place.lng),
      destinationName: place.shortName,
    );
  }

  Future<void> getRoute({
    required LatLng destination,
    required String destinationName,
  }) async {
    if (state.myLocation == null) return;
    emit(state.copyWith(
      destination: destination,
      destinationName: destinationName,
      routeStatus: MapRouteStatus.loading,
    ));
    final result = await _getRouteUseCase(
      origin: state.myLocation!,
      destination: destination,
    );
    result.fold(
      (failure) => emit(state.copyWith(
        routeStatus: MapRouteStatus.error,
        routeError: failure.message,
      )),
      (route) => emit(state.copyWith(
        route: route,
        routeStatus: MapRouteStatus.ready,
      )),
    );
  }

  void clearRoute() {
    emit(state.copyWith(clearRoute: true, routeStatus: MapRouteStatus.idle));
  }

  void clearSearch() {
    _searchDebounce?.cancel();
    emit(state.copyWith(suggestions: [], isSearching: false));
  }

  void setTileUrl(String url) {
    emit(state.copyWith(tileUrl: url));
  }

  @override
  Future<void> close() {
    _searchDebounce?.cancel();
    _locationDebounce?.cancel();
    return super.close();
  }
}