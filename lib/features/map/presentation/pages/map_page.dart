// import 'dart:async';

// import 'package:drift_app/features/map/presentation/widgets/map_marker.dart';
// import 'package:drift_app/features/saved_location/domain/entities/saved_location.dart';
// import 'package:drift_app/features/saved_location/presentation/cubits/saved_locations_cubit.dart';
// import 'package:drift_app/features/saved_location/presentation/pages/add_location_page.dart';
// import 'package:drift_app/features/saved_location/presentation/widgets/saved_location_options_dialog.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:flutter_map/flutter_map.dart';
// import 'package:latlong2/latlong.dart';

// import '../../../../core/config/app_config.dart';
// import '../../../../core/di/injection.dart';
// import '../../../../core/theme/theme_cubit.dart';
// import '../../../../core/utils/extensions.dart';
// import '../cubit/map_cubit.dart';
// import '../widgets/fab_btn.dart';
// import '../widgets/map_drawer.dart';

// import '../widgets/mini_card.dart';
// import '../widgets/trip_bottom_sheet.dart';

// class MapPage extends StatefulWidget {
//   const MapPage({super.key});
//   static const String id = 'map_page';

//   static String get userId => FirebaseAuth.instance.currentUser?.uid ?? '';

//   @override
//   State<MapPage> createState() => _MapPageState();
// }

// class _MapPageState extends State<MapPage> {
//   final _mapCtrl = MapController();
//   final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
//   final GlobalKey<TripBottomSheetState> _tripSheetKey = GlobalKey<TripBottomSheetState>();

//   String _tileUrl = AppConfig.darkTileUrl;
//   bool _mapReady = false;

//   late final MapCubit _mapCubit;
//   late final SavedLocationsCubit _savedLocationsCubit;

//   @override
//   void initState() {
//     super.initState();
//     _mapCubit = sl<MapCubit>()..initLocation();
//     _savedLocationsCubit = sl<SavedLocationsCubit>()
//       ..startWatching(MapPage.userId);
//   }

//   @override
//   void dispose() {
//     _mapCubit.close();
//     _savedLocationsCubit.close();
//     super.dispose();
//   }

//   void _onMapReady() {
//     setState(() => _mapReady = true);
//   }

//   Future<void> _goToSaved(SavedLocation loc) async {
//     final point = LatLng(loc.lat, loc.lng);
//     await _mapCubit.getRoute(
//       destination: point,
//       destinationName: loc.name,
//     );
//     _tripSheetKey.currentState?.prefillSearch(loc.name);
//   }

//   void _clearRoute() {
//     _mapCubit.clearRoute();
//     _tripSheetKey.currentState?.clearRoute();
//     if (_mapCubit.state.myLocation != null) {
//       _mapCtrl.move(_mapCubit.state.myLocation!, 15);
//     }
//   }

//   void _setTileUrl(String url) {
//     setState(() => _tileUrl = url);
//     _mapCubit.setTileUrl(url);
//   }

//   @override
//   Widget build(BuildContext context) {
//     final bottomPad = context.bottomPadding;
//     final topPad = context.topPadding;
//     final colors = context.colors;

//     return MultiBlocProvider(
//       providers: [
//         BlocProvider.value(value: _mapCubit),
//         BlocProvider.value(value: _savedLocationsCubit),
//       ],
//       child: Scaffold(
//         key: _scaffoldKey,
//         body: BlocListener<MapCubit, MapState>(
//           listener: (context, state) {
//             if (state.myLocation != null && _mapReady) {
//               if (state.locationStatus == MapLocationStatus.ready &&
//                   state.route == null) {
//                 _mapCtrl.move(state.myLocation!, 17);
//               }
//               if (state.route != null &&
//                   state.routeStatus == MapRouteStatus.ready) {
//                 _mapCtrl.fitCamera(
//                   CameraFit.bounds(
//                     bounds: LatLngBounds.fromPoints(state.route!.points),
//                     padding: const EdgeInsets.all(60),
//                   ),
//                 );
//                 _tripSheetKey.currentState?.updateRouteInfo(
//                   distanceKm: state.route!.distanceKm,
//                   durationMin: state.route!.durationMin,
//                 );
//               }
//             }
//           },
//           child: Stack(
//             children: [
//               // ── MAP ──────────────────────────────────────────────────────
//               BlocBuilder<MapCubit, MapState>(
//                 builder: (context, mapState) {
//                   return FlutterMap(
//                     mapController: _mapCtrl,
//                     options: MapOptions(
//                       initialCenter: const LatLng(
//                           AppConfig.defaultLat, AppConfig.defaultLng),
//                       initialZoom: 12,
//                       minZoom: 5,
//                       maxZoom: 19,
//                       onMapReady: _onMapReady,
//                       onTap: (_, point) {
//                         if (mapState.myLocation == null) return;
//                         _mapCubit.getRoute(
//                           destination: point,
//                           destinationName: 'Selected Location',
//                         );
//                         _tripSheetKey.currentState
//                             ?.prefillSearch('Selected Location');
//                       },
//                     ),
//                     children: [
//                       BlocListener<ThemeCubit, ThemeState>(
//                         listener: (ctx, themeState) {
//                           final url = themeState.themeMode == ThemeMode.light
//                               ? AppConfig.lightTileUrl
//                               : AppConfig.darkTileUrl;
//                           setState(() => _tileUrl = url);
//                         },
//                         child: TileLayer(
//                           urlTemplate: _tileUrl,
//                           subdomains: AppConfig.tileSubdomains,
//                           userAgentPackageName: 'com.example.drift',
//                           maxZoom: 19,
//                         ),
//                       ),
//                       if (mapState.route != null)
//                         PolylineLayer(
//                           polylines: [
//                             Polyline(
//                               points: mapState.route!.points,
//                               strokeWidth: 8,
//                               color: colors.primary,
//                               borderStrokeWidth: 2,
//                               borderColor: Colors.white.withOpacity(0.6),
//                             ),
//                           ],
//                         ),
//                       MarkerLayer(
//                         markers: [
//                           if (mapState.myLocation != null)
//                             Marker(
//                               point: mapState.myLocation!,
//                               width: 44,
//                               height: 44,
//                               child: const UserLocationMarker(),
//                             ),
//                           if (mapState.destination != null)
//                             Marker(
//                               point: mapState.destination!,
//                               width: 44,
//                               height: 44,
//                               child: const DestinationMarker(),
//                             ),
//                         ],
//                       ),
//                     ],
//                   );
//                 },
//               ),

//               // ── GPS LOADING ──────────────────────────────────────────────
//               BlocBuilder<MapCubit, MapState>(
//                 builder: (context, mapState) {
//                   if (!mapState.isLoadingLocation) return const SizedBox.shrink();
//                   return ColoredBox(
//                     color: Colors.black,
//                     child: Center(
//                       child: Column(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           CircularProgressIndicator(color: colors.primary),
//                           const SizedBox(height: 14),
//                           Text(
//                             'Getting your location...',
//                             style: TextStyle(
//                                 fontSize: 15, color: colors.onSurface),
//                           ),
//                         ],
//                       ),
//                     ),
//                   );
//                 },
//               ),

//               // ── TOP BAR ──────────────────────────────────────────────────
//               Positioned(
//                 top: topPad + 10,
//                 left: 16,
//                 right: 16,
//                 child: Row(
//                   children: [
//                     Expanded(
//                       child: BlocBuilder<SavedLocationsCubit,
//                           SavedLocationsState>(
//                         builder: (context, state) {
//                           final locations =
//                               state is SavedLocationsLoaded ? state.locations : <SavedLocation>[];
//                           if (locations.isEmpty) return const SizedBox.shrink();
//                           return SizedBox(
//                             height: 65,
//                             child: ListView.separated(
//                               scrollDirection: Axis.horizontal,
//                               itemCount: locations.length,
//                               separatorBuilder: (_, __) =>
//                                   const SizedBox(width: 8),
//                               itemBuilder: (_, i) => MiniCard(
//                                 label: locations[i].name,
//                                 onTap: () => _goToSaved(locations[i]),
//                                 onLongPress: () =>
//                                     showSavedLocationOptionsDialog(
//                                   context,
//                                   locations[i],
//                                   _savedLocationsCubit,
//                                 ),
//                               ),
//                             ),
//                           );
//                         },
//                       ),
//                     ),
//                     const SizedBox(width: 8),
//                     _GlassIconButton(
//                       icon: Icons.menu_rounded,
//                       onTap: () =>
//                           _scaffoldKey.currentState?.openEndDrawer(),
//                     ),
//                   ],
//                 ),
//               ),

//               // ── FAB BUTTONS ──────────────────────────────────────────────
//               BlocBuilder<MapCubit, MapState>(
//                 builder: (context, mapState) {
//                   return Positioned(
//                     bottom: 200,
//                     right: 16,
//                     child: Column(
//                       children: [
//                         FabBtn(
//                           icon: Icons.light_mode,
//                           color: colors.onSurface,
//                           onTap: () => _setTileUrl(AppConfig.lightTileUrl),
//                         ),
//                         const SizedBox(height: 8),
//                         FabBtn(
//                           icon: Icons.dark_mode,
//                           color: colors.onSurface,
//                           onTap: () => _setTileUrl(AppConfig.darkTileUrl),
//                         ),
//                         const SizedBox(height: 8),
//                         FabBtn(
//                           icon: Icons.my_location_rounded,
//                           color: colors.onSurface,
//                           onTap: () {
//                             if (mapState.myLocation != null) {
//                               _mapCtrl.move(mapState.myLocation!, 16);
//                             }
//                           },
//                         ),
//                         const SizedBox(height: 8),
//                         FabBtn(
//                           icon: Icons.add_location_alt_rounded,
//                           color: colors.onSurface,
//                           onTap: () => _openAddLocationSheet(context),
//                         ),
//                         if (mapState.destination != null) ...[
//                           const SizedBox(height: 8),
//                           FabBtn(
//                             icon: Icons.clear_rounded,
//                             color: Colors.red,
//                             onTap: _clearRoute,
//                           ),
//                         ],
//                       ],
//                     ),
//                   );
//                 },
//               ),

//               // ── ROUTE LOADING ────────────────────────────────────────────
//               BlocBuilder<MapCubit, MapState>(
//                 builder: (context, mapState) {
//                   if (!mapState.isLoadingRoute) return const SizedBox.shrink();
//                   return Positioned(
//                     bottom: bottomPad + 180,
//                     left: 0,
//                     right: 0,
//                     child: const Center(child: _LoadingPill()),
//                   );
//                 },
//               ),

//               // ── TRIP BOTTOM SHEET ────────────────────────────────────────
//               BlocBuilder<MapCubit, MapState>(
//                 builder: (context, mapState) {
//                   return Positioned.fill(
//                     child: TripBottomSheet(
//                       key: _tripSheetKey,
//                       myLocation: mapState.myLocation,
//                       onDestinationSelected: (point, cityName) {
//                         _mapCubit.getRoute(
//                           destination: point,
//                           destinationName: cityName,
//                         );
//                       },
//                       onSearchChanged: (q) => _mapCubit.onSearchChanged(q),
//                       suggestions: mapState.suggestions,
//                       isLoadingSearch: mapState.isSearching,
//                       onClear: () {
//                         _mapCubit.clearRoute();
//                         _mapCubit.clearSearch();
//                         if (mapState.myLocation != null) {
//                           _mapCtrl.move(mapState.myLocation!, 15);
//                         }
//                       },
//                       onSuggestionSelected: (place) {
//                         _mapCubit.selectSuggestion(place);
//                       },
//                     ),
//                   );
//                 },
//               ),
//             ],
//           ),
//         ),
//         endDrawer: const MapDrawer(),
//       ),
//     );
//   }

//   void _openAddLocationSheet(BuildContext context) {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (_) => BlocProvider.value(
//         value: _savedLocationsCubit,
//         child: AddLocationPage(userId: MapPage.userId),
//       ),
//     );
//   }
// }

// class _GlassIconButton extends StatelessWidget {
//   final IconData icon;
//   final VoidCallback onTap;
//   const _GlassIconButton({required this.icon, required this.onTap});

//   @override
//   Widget build(BuildContext context) {
//     final colors = context.colors;
//     return Container(
//       padding: const EdgeInsets.all(3),
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(19),
//         color: Colors.white.withOpacity(0.05),
//         border: Border.all(color: colors.onSurface.withOpacity(0.4), width: 1),
//       ),
//       child: IconButton(
//         onPressed: onTap,
//         icon: Icon(icon, color: colors.onSurface),
//       ),
//     );
//   }
// }

// class _LoadingPill extends StatelessWidget {
//   const _LoadingPill();

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(30),
//         boxShadow: [
//           BoxShadow(
//               color: Colors.black.withOpacity(0.1), blurRadius: 12),
//         ],
//       ),
//       child: const Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           SizedBox(
//             width: 18,
//             height: 18,
//             child: CircularProgressIndicator(
//               strokeWidth: 2.5,
//               color: Color(0xFF4285F4),
//             ),
//           ),
//           SizedBox(width: 12),
//           Text(
//             'Calculating route...',
//             style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
//           ),
//         ],
//       ),
//     );
//   }
// }


import 'dart:async';

import 'package:drift_app/features/map/presentation/widgets/map_marker.dart';
import 'package:drift_app/features/saved_location/domain/entities/saved_location.dart';
import 'package:drift_app/features/saved_location/presentation/cubits/saved_locations_cubit.dart';
import 'package:drift_app/features/saved_location/presentation/pages/add_location_page.dart';
import 'package:drift_app/features/saved_location/presentation/widgets/saved_location_options_dialog.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../shared/widgets/feedback/cached_avatar.dart';
import '../cubit/map_cubit.dart';
import '../widgets/build_handle.dart';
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
  final GlobalKey<TripBottomSheetState> _tripSheetKey = GlobalKey<TripBottomSheetState>();

  String _tileUrl = AppConfig.darkTileUrl;
  bool _mapReady = false;

  late final MapCubit _mapCubit;
  late final SavedLocationsCubit _savedLocationsCubit;
  late final TripCubit _tripCubit;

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

  Future<void> _goToSaved(SavedLocation loc) async {
    final point = LatLng(loc.lat, loc.lng);
    await _mapCubit.getRoute(
      destination: point,
      destinationName: loc.name,
    );
    _tripSheetKey.currentState?.prefillSearch(loc.name);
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
        body: BlocListener<MapCubit, MapState>(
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
                      onTap: (_, point) {
                        if (mapState.myLocation == null) return;
                        _mapCubit.getRoute(
                          destination: point,
                          destinationName: 'Selected Location',
                        );
                        _tripSheetKey.currentState
                            ?.prefillSearch('Selected Location');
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
                            final tripState =
                                context.watch<TripCubit>().state;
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
                                child: const _DriverApproachingMarker(),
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
                  if (!mapState.isLoadingLocation) return const SizedBox.shrink();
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
                      child: BlocBuilder<SavedLocationsCubit,
                          SavedLocationsState>(
                        builder: (context, state) {
                          final locations =
                              state is SavedLocationsLoaded ? state.locations : <SavedLocation>[];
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
                    _GlassIconButton(
                      icon: Icons.menu_rounded,
                      onTap: () =>
                          _scaffoldKey.currentState?.openEndDrawer(),
                    ),
                  ],
                ),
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
                    child: const Center(child: _LoadingPill()),
                  );
                },
              ),

              // ── TRIP BOTTOM SHEET ────────────────────────────────────────
              BlocBuilder<MapCubit, MapState>(
                builder: (context, mapState) {
                  return Positioned.fill(
                    child: TripBottomSheet(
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

class _GlassIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _GlassIconButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(19),
        color: Colors.white.withOpacity(0.05),
        border: Border.all(color: colors.onSurface.withOpacity(0.4), width: 1),
      ),
      child: IconButton(
        onPressed: onTap,
        icon: Icon(icon, color: colors.onSurface),
      ),
    );
  }
}

class _LoadingPill extends StatelessWidget {
  const _LoadingPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.1), blurRadius: 12),
        ],
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: Color(0xFF4285F4),
            ),
          ),
          SizedBox(width: 12),
          Text(
            'Calculating route...',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

class _DriverApproachingMarker extends StatelessWidget {
  const _DriverApproachingMarker();

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF00C9A7).withOpacity(0.2),
          ),
        ),
        Container(
          width: 30,
          height: 30,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xFF00C9A7),
          ),
          child: const Icon(
            Icons.directions_car_rounded,
            color: Colors.white,
            size: 16,
          ),
        ),
      ],
    );
  }
}