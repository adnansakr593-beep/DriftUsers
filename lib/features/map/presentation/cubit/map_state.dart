part of 'map_cubit.dart';

enum MapLocationStatus { initial, loading, ready, error }
enum MapRouteStatus { idle, loading, ready, error }

class MapState extends Equatable {
  final LatLng? myLocation;
  final MapLocationStatus locationStatus;
  final String? locationError;

  final LatLng? destination;
  final String? destinationName;
  final RouteResult? route;
  final MapRouteStatus routeStatus;
  final String? routeError;

  final List<PlaceSuggestion> suggestions;
  final bool isSearching;

  final String tileUrl;

  const MapState({
    this.myLocation,
    this.locationStatus = MapLocationStatus.initial,
    this.locationError,
    this.destination,
    this.destinationName,
    this.route,
    this.routeStatus = MapRouteStatus.idle,
    this.routeError,
    this.suggestions = const [],
    this.isSearching = false,
    this.tileUrl = AppConfig.darkTileUrl,
  });

  bool get isLoadingLocation => locationStatus == MapLocationStatus.loading;
  bool get isLoadingRoute => routeStatus == MapRouteStatus.loading;
  bool get hasRoute => route != null;
  bool get hasLocation => myLocation != null;

  MapState copyWith({
    LatLng? myLocation,
    MapLocationStatus? locationStatus,
    String? locationError,
    LatLng? destination,
    String? destinationName,
    RouteResult? route,
    bool clearRoute = false,
    MapRouteStatus? routeStatus,
    String? routeError,
    List<PlaceSuggestion>? suggestions,
    bool? isSearching,
    String? tileUrl,
  }) {
    return MapState(
      myLocation: myLocation ?? this.myLocation,
      locationStatus: locationStatus ?? this.locationStatus,
      locationError: locationError ?? this.locationError,
      destination: destination ?? (clearRoute ? null : this.destination),
      destinationName:
          destinationName ?? (clearRoute ? null : this.destinationName),
      route: clearRoute ? null : (route ?? this.route),
      routeStatus: routeStatus ?? this.routeStatus,
      routeError: routeError ?? this.routeError,
      suggestions: suggestions ?? this.suggestions,
      isSearching: isSearching ?? this.isSearching,
      tileUrl: tileUrl ?? this.tileUrl,
    );
  }

  @override
  List<Object?> get props => [
        myLocation,
        locationStatus,
        locationError,
        destination,
        destinationName,
        route,
        routeStatus,
        routeError,
        suggestions,
        isSearching,
        tileUrl,
      ];
}