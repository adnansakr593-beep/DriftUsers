import 'dart:async';
import 'package:drift_app/features/map/presentation/widgets/driver_approaching_marker.dart';
import 'package:drift_app/features/map/presentation/widgets/eta_pill.dart';
import 'package:drift_app/features/map/presentation/widgets/glass_icon_button.dart';
import 'package:drift_app/features/map/presentation/widgets/loading_pill.dart';
import 'package:drift_app/features/map/presentation/widgets/map_marker.dart';
import 'package:drift_app/features/saved_location/domain/entities/saved_location.dart';
import 'package:drift_app/features/saved_location/presentation/cubits/saved_locations_cubit.dart';
import 'package:drift_app/features/saved_location/presentation/pages/add_location_page.dart';
import 'package:drift_app/features/saved_location/presentation/widgets/saved_location_options_dialog.dart';
import 'package:drift_app/features/trips/presentation/widgets/reating_dialog.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../core/utils/extensions.dart';
import '../../domain/entities/route_result.dart';
import '../../domain/usecases/get_route_usecase.dart';
import '../../domain/usecases/reverse_geocode_usecase.dart';
import '../cubit/map_cubit.dart';
import '../widgets/fab_btn.dart';
import '../widgets/map_drawer.dart';

import '../widgets/mini_card.dart';
import '../widgets/trip_bottom_sheet.dart';
import '../../../../features/trips/presentation/cubit/trip_cubit.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});
  static const String id = 'map_page';

  static String get userId => FirebaseAuth.instance.currentUser?.uid ?? '';

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final _mapCtrl = MapController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey<TripBottomSheetState> _tripSheetKey =
      GlobalKey<TripBottomSheetState>();

  String _tileUrl = AppConfig.darkTileUrl;
  bool _mapReady = false;

  late final MapCubit _mapCubit;
  late final SavedLocationsCubit _savedLocationsCubit;
  late final TripCubit _tripCubit;

  // Live driver-to-rider (or driver-to-destination) route, refreshed as
  // the driver's GPS position streams in through the trip document.
  RouteResult? _driverRoute;
  LatLng? _driverRouteLastFetchedFrom;
  bool _fetchingDriverRoute = false;

  // Tracks which completed trip ids already triggered the rating dialog
  // in this session, so the dialog is never shown twice for the same trip.
  final Set<String> _ratingDialogShownFor = {};

  @override
  void initState() {
    super.initState();
    _mapCubit = sl<MapCubit>()..initLocation();
    _savedLocationsCubit = sl<SavedLocationsCubit>()
      ..startWatching(MapPage.userId);
    _tripCubit = sl<TripCubit>();
    if (MapPage.userId.isNotEmpty) {
      _tripCubit.resumeListening(MapPage.userId);
    }
  }

  @override
  void dispose() {
    _mapCubit.close();
    _savedLocationsCubit.close();
    _tripCubit.close();
    super.dispose();
  }

  void _onMapReady() {
    setState(() => _mapReady = true);
  }

  /// Returns a human-readable "lat, lng" fallback string used whenever a
  /// real address cannot be resolved. This is shown to the rider AND to
  /// the driver instead of any generic placeholder text.
  String _coordsString(LatLng point) =>
      '${point.latitude.toStringAsFixed(5)}, ${point.longitude.toStringAsFixed(5)}';

  /// Resolves a real, human-readable address for [point] via reverse
  /// geocoding. Falls back to the raw coordinates if reverse geocoding
  /// fails or returns an empty result — never a generic label like
  /// "Selected Location" or "Destination".
  Future<String> _resolveAddressOrCoords(LatLng point) async {
    try {
      final result =
          await sl<ReverseGeocodeUseCase>()(point.latitude, point.longitude);
      return result.fold(
        (_) => _coordsString(point),
        (address) => address.trim().isNotEmpty ? address : _coordsString(point),
      );
    } catch (_) {
      return _coordsString(point);
    }
  }

  Future<void> _goToSaved(SavedLocation loc) async {
    final point = LatLng(loc.lat, loc.lng);
    // The driver must always see the real resolved address, never the
    // rider's custom label. Prefer the address already stored alongside
    // the saved location; if it's missing, resolve it live.
    final actualAddress = loc.address.trim().isNotEmpty
        ? loc.address
        : await _resolveAddressOrCoords(point);
    await _mapCubit.getRoute(
      destination: point,
      destinationName: actualAddress,
    );
    // The rider still sees their own custom label in the search bar, but
    // the trip sheet also tracks the real address for submission.
    _tripSheetKey.currentState
        ?.prefillSearch(loc.name, actualAddress: actualAddress);
  }

  void _clearRoute() {
    _mapCubit.clearRoute();
    _tripSheetKey.currentState?.clearRoute();
    if (_mapCubit.state.myLocation != null) {
      _mapCtrl.move(_mapCubit.state.myLocation!, 15);
    }
  }

  void _setTileUrl(String url) {
    setState(() => _tileUrl = url);
    _mapCubit.setTileUrl(url);
  }

  Future<void> _refreshDriverRoute({
    required LatLng driverLocation,
    required LatLng target,
  }) async {
    if (_fetchingDriverRoute) return;

    if (_driverRouteLastFetchedFrom != null) {
      const calc = Distance();
      final movedMeters = calc.as(
        LengthUnit.Meter,
        _driverRouteLastFetchedFrom!,
        driverLocation,
      );
      if (movedMeters < 120 && _driverRoute != null) return;
    }

    _fetchingDriverRoute = true;
    try {
      final result = await sl<GetRouteUseCase>()(
        origin: driverLocation,
        destination: target,
      );
      result.fold(
        (_) {},
        (route) {
          if (!mounted) return;
          setState(() {
            _driverRoute = route;
            _driverRouteLastFetchedFrom = driverLocation;
          });
        },
      );
    } finally {
      _fetchingDriverRoute = false;
    }
  }

  void _clearDriverRoute() {
    if (_driverRoute == null && _driverRouteLastFetchedFrom == null) return;
    setState(() {
      _driverRoute = null;
      _driverRouteLastFetchedFrom = null;
    });
  }

  // changed _maybeShowRatingDialog:
  void _maybeShowRatingDialog(TripState tripState) {
    if (tripState is! TripCompleted) return;
    final trip = tripState.trip;
    if (!trip.hasDriver) return;
    if (trip.driverRatingSubmitted) return;
    if (_ratingDialogShownFor.contains(trip.id)) return;

    _ratingDialogShownFor.add(trip.id);
    // Capture the theme synchronously, at the correct map_page ancestor,
    // before the async post-frame gap. Resolving Theme.of(context) only
    // after the frame callback fires can race with Navigator/Overlay
    // rebuilds triggered by the same trip-completion state change,
    // producing a dialog with the wrong (default) DialogTheme/text style.
    final capturedTheme = Theme.of(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ratingDialog(
        context,
        tripId: trip.id,
        driverId: trip.driverId!,
        driverName: trip.driverName ?? 'your driver',
        theme: capturedTheme,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomPad = context.bottomPadding;
    final topPad = context.topPadding;
    final colors = context.colors;

    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _mapCubit),
        BlocProvider.value(value: _savedLocationsCubit),
        BlocProvider.value(value: _tripCubit),
      ],
      child: Scaffold(
        key: _scaffoldKey,
        body: MultiBlocListener(
          listeners: [
            BlocListener<MapCubit, MapState>(
              listener: (context, state) {
                if (state.myLocation != null && _mapReady) {
                  if (state.locationStatus == MapLocationStatus.ready &&
                      state.route == null) {
                    _mapCtrl.move(state.myLocation!, 17);
                  }
                  if (state.route != null &&
                      state.routeStatus == MapRouteStatus.ready) {
                    _mapCtrl.fitCamera(
                      CameraFit.bounds(
                        bounds: LatLngBounds.fromPoints(state.route!.points),
                        padding: const EdgeInsets.all(60),
                      ),
                    );
                    _tripSheetKey.currentState?.updateRouteInfo(
                      distanceKm: state.route!.distanceKm,
                      durationMin: state.route!.durationMin,
                    );
                  }
                }
              },
            ),
            BlocListener<TripCubit, TripState>(
              listener: (context, tripState) {
                LatLng? driverLoc;
                LatLng? target;

                if (tripState is TripDriverAccepted) {
                  driverLoc = tripState.trip.driverLocation;
                  target = tripState.trip.userLocation;
                } else if (tripState is TripDriverArrived) {
                  driverLoc = tripState.trip.driverLocation;
                  target = tripState.trip.userLocation;
                } else if (tripState is TripInProgress) {
                  driverLoc = tripState.trip.driverLocation;
                  target = tripState.trip.destination;
                } else {
                  _clearDriverRoute();
                }

                if (driverLoc != null && target != null) {
                  _refreshDriverRoute(
                      driverLocation: driverLoc, target: target);
                }

                _maybeShowRatingDialog(tripState);
              },
            ),
          ],
          child: Stack(
            children: [
              // ── MAP ──────────────────────────────────────────────────────
              BlocBuilder<MapCubit, MapState>(
                builder: (context, mapState) {
                  return FlutterMap(
                    mapController: _mapCtrl,
                    options: MapOptions(
                      initialCenter: const LatLng(
                          AppConfig.defaultLat, AppConfig.defaultLng),
                      initialZoom: 12,
                      minZoom: 5,
                      maxZoom: 19,
                      onMapReady: _onMapReady,
                      onTap: (_, point) async {
                        if (mapState.myLocation == null) return;
                        // Resolve the real address for wherever the rider
                        // taps on the map. Never fall back to a generic
                        // label — coordinates are used instead if reverse
                        // geocoding fails.
                        final address = await _resolveAddressOrCoords(point);
                        _mapCubit.getRoute(
                          destination: point,
                          destinationName: address,
                        );
                        _tripSheetKey.currentState
                            ?.prefillSearch(address, actualAddress: address);
                      },
                    ),
                    children: [
                      BlocListener<ThemeCubit, ThemeState>(
                        listener: (ctx, themeState) {
                          final url = themeState.themeMode == ThemeMode.light
                              ? AppConfig.lightTileUrl
                              : AppConfig.darkTileUrl;
                          setState(() => _tileUrl = url);
                        },
                        child: TileLayer(
                          urlTemplate: _tileUrl,
                          subdomains: AppConfig.tileSubdomains,
                          userAgentPackageName: 'com.example.drift',
                          maxZoom: 19,
                        ),
                      ),
                      if (mapState.route != null)
                        PolylineLayer(
                          polylines: [
                            Polyline(
                              points: mapState.route!.points,
                              strokeWidth: 8,
                              color: colors.primary,
                              borderStrokeWidth: 2,
                              borderColor: Colors.white.withOpacity(0.6),
                            ),
                          ],
                        ),
                      if (_driverRoute != null)
                        PolylineLayer(
                          polylines: [
                            Polyline(
                              points: _driverRoute!.points,
                              strokeWidth: 6,
                              color: const Color(0xFF00C9A7),
                              borderStrokeWidth: 2,
                              borderColor: Colors.white.withOpacity(0.6),
                            ),
                          ],
                        ),
                      MarkerLayer(
                        markers: [
                          if (mapState.myLocation != null)
                            Marker(
                              point: mapState.myLocation!,
                              width: 44,
                              height: 44,
                              child: const UserLocationMarker(),
                            ),
                          if (mapState.destination != null)
                            Marker(
                              point: mapState.destination!,
                              width: 44,
                              height: 44,
                              child: const DestinationMarker(),
                            ),
                          // Driver location from active trip
                          ...() {
                            final tripState = context.watch<TripCubit>().state;
                            LatLng? driverLoc;
                            if (tripState is TripDriverAccepted) {
                              driverLoc = tripState.trip.driverLocation;
                            } else if (tripState is TripDriverArrived) {
                              driverLoc = tripState.trip.driverLocation;
                            } else if (tripState is TripInProgress) {
                              driverLoc = tripState.trip.driverLocation;
                            }
                            if (driverLoc == null) return <Marker>[];
                            return [
                              Marker(
                                point: driverLoc,
                                width: 44,
                                height: 44,
                                child: const DriverApproachingMarker(),
                              ),
                            ];
                          }(),
                        ],
                      ),
                    ],
                  );
                },
              ),

              // ── GPS LOADING ──────────────────────────────────────────────
              BlocBuilder<MapCubit, MapState>(
                builder: (context, mapState) {
                  if (!mapState.isLoadingLocation) {
                    return const SizedBox.shrink();
                  }
                  return ColoredBox(
                    color: Colors.black,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(color: colors.primary),
                          const SizedBox(height: 14),
                          Text(
                            'Getting your location...',
                            style: TextStyle(
                                fontSize: 15, color: colors.onSurface),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),

              // ── TOP BAR ──────────────────────────────────────────────────
              Positioned(
                top: topPad + 10,
                left: 16,
                right: 16,
                child: Row(
                  children: [
                    Expanded(
                      child:
                          BlocBuilder<SavedLocationsCubit, SavedLocationsState>(
                        builder: (context, state) {
                          final locations = state is SavedLocationsLoaded
                              ? state.locations
                              : <SavedLocation>[];
                          if (locations.isEmpty) return const SizedBox.shrink();
                          return SizedBox(
                            height: 65,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: locations.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: 8),
                              itemBuilder: (_, i) => MiniCard(
                                label: locations[i].name,
                                onTap: () => _goToSaved(locations[i]),
                                onLongPress: () =>
                                    showSavedLocationOptionsDialog(
                                  context,
                                  locations[i],
                                  _savedLocationsCubit,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    GlassIconButton(
                      icon: Icons.menu_rounded,
                      onTap: () => _scaffoldKey.currentState?.openEndDrawer(),
                    ),
                  ],
                ),
              ),

              // ── LIVE ETA PILL ────────────────────────────────────────────
              BlocBuilder<TripCubit, TripState>(
                builder: (context, tripState) {
                  int? eta;
                  double? dist;
                  if (tripState is TripDriverAccepted) {
                    eta = tripState.trip.etaMinutes;
                    dist = tripState.trip.remainingDistanceKm;
                  } else if (tripState is TripDriverArrived) {
                    eta = tripState.trip.etaMinutes;
                    dist = tripState.trip.remainingDistanceKm;
                  } else if (tripState is TripInProgress) {
                    eta = tripState.trip.etaMinutes;
                    dist = tripState.trip.remainingDistanceKm;
                  }
                  if (eta == null || dist == null) {
                    return const SizedBox.shrink();
                  }
                  return Positioned(
                    top: topPad + 80,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: EtaPill(eta: eta, distanceKm: dist),
                    ),
                  );
                },
              ),

              // ── FAB BUTTONS ──────────────────────────────────────────────
              BlocBuilder<MapCubit, MapState>(
                builder: (context, mapState) {
                  return Positioned(
                    bottom: 200,
                    right: 16,
                    child: Column(
                      children: [
                        FabBtn(
                          icon: Icons.light_mode,
                          color: colors.onSurface,
                          onTap: () => _setTileUrl(AppConfig.lightTileUrl),
                        ),
                        const SizedBox(height: 8),
                        FabBtn(
                          icon: Icons.dark_mode,
                          color: colors.onSurface,
                          onTap: () => _setTileUrl(AppConfig.darkTileUrl),
                        ),
                        const SizedBox(height: 8),
                        FabBtn(
                          icon: Icons.my_location_rounded,
                          color: colors.onSurface,
                          onTap: () {
                            if (mapState.myLocation != null) {
                              _mapCtrl.move(mapState.myLocation!, 16);
                            }
                          },
                        ),
                        const SizedBox(height: 8),
                        FabBtn(
                          icon: Icons.add_location_alt_rounded,
                          color: colors.onSurface,
                          onTap: () => _openAddLocationSheet(context),
                        ),
                        if (mapState.destination != null) ...[
                          const SizedBox(height: 8),
                          FabBtn(
                            icon: Icons.clear_rounded,
                            color: Colors.red,
                            onTap: _clearRoute,
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),

              // ── ROUTE LOADING ────────────────────────────────────────────
              BlocBuilder<MapCubit, MapState>(
                builder: (context, mapState) {
                  if (!mapState.isLoadingRoute) return const SizedBox.shrink();
                  return Positioned(
                    bottom: bottomPad + 180,
                    left: 0,
                    right: 0,
                    child: const Center(child: LoadingPill()),
                  );
                },
              ),

              // ── TRIP BOTTOM SHEET ────────────────────────────────────────
              BlocBuilder<MapCubit, MapState>(
                builder: (context, mapState) {
                  return Positioned.fill(
                    child: TripBottomSheet(
                      destination: mapState.destination,
                      key: _tripSheetKey,
                      myLocation: mapState.myLocation,
                      onDestinationSelected: (point, cityName) {
                        _mapCubit.getRoute(
                          destination: point,
                          destinationName: cityName,
                        );
                      },
                      onSearchChanged: (q) => _mapCubit.onSearchChanged(q),
                      suggestions: mapState.suggestions,
                      isLoadingSearch: mapState.isSearching,
                      onClear: () {
                        _mapCubit.clearRoute();
                        _mapCubit.clearSearch();
                        if (mapState.myLocation != null) {
                          _mapCtrl.move(mapState.myLocation!, 15);
                        }
                      },
                      onSuggestionSelected: (place) {
                        _mapCubit.selectSuggestion(place);
                      },
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        endDrawer: const MapDrawer(),
      ),
    );
  }

  void _openAddLocationSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: _savedLocationsCubit,
        child: AddLocationPage(userId: MapPage.userId),
      ),
    );
  }
}
