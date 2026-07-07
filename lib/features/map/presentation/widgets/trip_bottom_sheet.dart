// import 'dart:async';
// import 'package:drift_app/features/map/presentation/widgets/build_handle.dart';
// import 'package:drift_app/features/map/presentation/widgets/route_info.dart';
// import 'package:drift_app/features/map/presentation/widgets/search_bar.dart';
// import 'package:flutter/material.dart';
// import 'package:latlong2/latlong.dart';

// import '../../../../core/config/app_config.dart';
// import '../../../../features/map/domain/entities/place_suggestion.dart';
// import '../../../../shared/widgets/glass_container.dart';
// import 'mode_tabs.dart';
// import 'price_editor.dart';
// import 'suggestions_list.dart';
// import 'start_button.dart';
// import '../../data/models/mode_info.dart';

// enum TripMode { ride, cityToCity, delivery, takeMeOut }

// enum TripState { idle, searchingDriver, driverFound }

// class TripBottomSheet extends StatefulWidget {
//   final LatLng? myLocation;
//   final Function(LatLng destination, String cityName) onDestinationSelected;
//   final VoidCallback onClear;
//   final void Function(String query) onSearchChanged;
//   final List<PlaceSuggestion> suggestions;
//   final bool isLoadingSearch;
//   final void Function(PlaceSuggestion) onSuggestionSelected;

//   const TripBottomSheet({
//     super.key,
//     required this.myLocation,
//     required this.onDestinationSelected,
//     required this.onClear,
//     required this.onSearchChanged,
//     required this.suggestions,
//     required this.isLoadingSearch,
//     required this.onSuggestionSelected,
//   });

//   @override
//   State<TripBottomSheet> createState() => TripBottomSheetState();
// }

// class TripBottomSheetState extends State<TripBottomSheet>
//     with TickerProviderStateMixin {
//   TripMode selectedMode = TripMode.ride;
//   TripState tripState = TripState.idle;

//   final TextEditingController citySearchController = TextEditingController();
//   bool _showSuggestions = false;

//   String? selectedCity;
//   double price = 0;
//   double basePriceKm = AppConfig.priceRidePerKm;
//   double? routeDistanceKm;
//   double? routeDurationMin;
//   bool _hasRoute = false;

//   int _driversFound = 0;
//   Timer? _driverSearchTimer;
//   late AnimationController pulseController;
//   late AnimationController _slideController;
//   late Animation<double> _slideAnimation;

//   final DraggableScrollableController _sheetController =
//       DraggableScrollableController();

//   static const Map<TripMode, ModeInfo> modeInfo = {
//     TripMode.ride: ModeInfo(
//       icon: Icons.directions_car_rounded,
//       label: 'Ride',
//       color: Color(0xFF6C63FF),
//     ),
//     TripMode.cityToCity: ModeInfo(
//       icon: Icons.route_rounded,
//       label: 'City to City',
//       color: Color(0xFF00C9A7),
//     ),
//     TripMode.delivery: ModeInfo(
//       icon: Icons.delivery_dining_rounded,
//       label: 'Delivery',
//       color: Color(0xFFFF6B6B),
//     ),
//     TripMode.takeMeOut: ModeInfo(
//       icon: Icons.explore_rounded,
//       label: 'Take Me Out',
//       color: Color(0xFFFFBE0B),
//     ),
//   };

//   @override
//   void initState() {
//     super.initState();
//     pulseController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 900),
//     )..repeat(reverse: true);

//     _slideController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 400),
//     );
//     _slideAnimation = CurvedAnimation(
//       parent: _slideController,
//       curve: Curves.easeOutCubic,
//     );
//   }

//   @override
//   void dispose() {
//     _driverSearchTimer?.cancel();
//     pulseController.dispose();
//     _slideController.dispose();
//     citySearchController.dispose();
//     super.dispose();
//   }

//   @override
//   void didUpdateWidget(TripBottomSheet old) {
//     super.didUpdateWidget(old);
//     if (widget.suggestions != old.suggestions) {
//       setState(() {
//         _showSuggestions = widget.suggestions.isNotEmpty;
//       });
//     }
//   }

//   void onSearchChanged(String value) {
//     widget.onSearchChanged(value);
//     if (value.trim().length < 2) {
//       setState(() => _showSuggestions = false);
//     }
//   }

//   void selectPlace(PlaceSuggestion place) {
//     setState(() {
//       selectedCity = place.shortName;
//       citySearchController.text = place.shortName;
//       _showSuggestions = false;
//     });
//     widget.onSuggestionSelected(place);
//     widget.onDestinationSelected(LatLng(place.lat, place.lng), place.shortName);
//     _expandSheet();
//   }

//   void _expandSheet() {
//     _sheetController.animateTo(
//       0.55,
//       duration: const Duration(milliseconds: 350),
//       curve: Curves.easeOutCubic,
//     );
//   }

//   void updateRouteInfo({required double distanceKm, required double durationMin}) {
//     final base = _basePriceForMode(selectedMode);
//     setState(() {
//       routeDistanceKm = distanceKm;
//       routeDurationMin = durationMin;
//       basePriceKm = base;
//       price = (distanceKm * base).clamp(AppConfig.minPrice, AppConfig.maxPrice);
//       _hasRoute = true;
//     });
//     _slideController.forward(from: 0);
//   }

//   double _basePriceForMode(TripMode mode) => switch (mode) {
//         TripMode.ride => AppConfig.priceRidePerKm,
//         TripMode.cityToCity => AppConfig.priceCityPerKm,
//         TripMode.delivery => AppConfig.priceDeliveryPerKm,
//         TripMode.takeMeOut => AppConfig.priceTakeMeOutPerKm,
//       };

//   void clearRoute() {
//     setState(() {
//       _hasRoute = false;
//       selectedCity = null;
//       citySearchController.clear();
//       tripState = TripState.idle;
//       _driversFound = 0;
//       price = 0;
//       _showSuggestions = false;
//     });
//     _slideController.reverse();
//     _driverSearchTimer?.cancel();
//     widget.onClear();
//   }

//   void adjustPrice(double delta) {
//     if (tripState != TripState.idle) return;
//     setState(() => price = (price + delta).clamp(
//         AppConfig.minPriceAfterAdjust, AppConfig.maxPrice));
//   }

//   void startTrip() {
//     setState(() {
//       tripState = TripState.searchingDriver;
//       _driversFound = 0;
//     });
//     _expandSheet();

//     int elapsed = 0;
//     _driverSearchTimer = Timer.periodic(const Duration(seconds: 1), (t) {
//       elapsed += 2;
//       if (!mounted) {
//         t.cancel();
//         return;
//       }
//       if (elapsed >= 4 && (elapsed >= 14 || _randomBool(elapsed))) {
//         t.cancel();
//         setState(() {
//           tripState = TripState.driverFound;
//           _driversFound = 5;
//         });
//       }
//     });
//   }

//   bool _randomBool(int elapsed) {
//     final chance = (elapsed - 2) / 14.0;
//     return (DateTime.now().millisecondsSinceEpoch % 100) / 100.0 < chance;
//   }

//   void cancelSearch() {
//     _driverSearchTimer?.cancel();
//     setState(() {
//       tripState = TripState.idle;
//       _driversFound = 0;
//     });
//   }

//   void prefillSearch(String cityName) {
//     setState(() {
//       selectedCity = cityName;
//       citySearchController.text = cityName;
//       _showSuggestions = false;
//     });
//   }

//   String get hintText => switch (selectedMode) {
//         TripMode.ride => 'Where to?',
//         TripMode.cityToCity => 'Destination city...',
//         TripMode.delivery => 'Delivery address...',
//         TripMode.takeMeOut => 'Surprise me... or pick a city',
//       };

//   @override
//   Widget build(BuildContext context) {
//     final colors = Theme.of(context).colorScheme;
//     final priceEditable = tripState == TripState.idle;

//     return DraggableScrollableSheet(
//       controller: _sheetController,
//       initialChildSize: 0.22,
//       minChildSize: 0.14,
//       maxChildSize: 0.82,
//       snap: true,
//       snapSizes: const [0.22, 0.45, 0.82],
//       builder: (context, scrollController) {
//         return GlassContainer(
//           top: BorderSide(color: colors.onSurface.withOpacity(0.3), width: 1),
//           right: BorderSide(color: colors.onSurface.withOpacity(0.3), width: 1),
//           left: BorderSide(color: colors.onSurface.withOpacity(0.3), width: 1),
//           padding: const EdgeInsets.symmetric(horizontal: 0),
//           child: ListView(
//             controller: scrollController,
//             padding: EdgeInsets.zero,
//             children: [
//               const BuildHandle(),
//               ModeTabs(
//                 modeInfo: modeInfo,
//                 selectedMode: selectedMode,
//                 enabled: priceEditable,
//                 onTap: (mode) {
//                   setState(() => selectedMode = mode);
//                   if (_hasRoute && routeDistanceKm != null) {
//                     updateRouteInfo(
//                       distanceKm: routeDistanceKm!,
//                       durationMin: routeDurationMin ?? 0,
//                     );
//                   }
//                 },
//               ),
//               const SizedBox(height: 12),
//               SearchBarWidget(
//                 controller: citySearchController,
//                 loadingSearch: widget.isLoadingSearch,
//                 hintText: hintText,
//                 selectedCity: selectedCity,
//                 onChanged: onSearchChanged,
//                 onPressed: clearRoute,
//               ),
//               if (_showSuggestions && widget.suggestions.isNotEmpty)
//                 SuggestionsList(
//                   suggestions: widget.suggestions,
//                   onTap: selectPlace,
//                 ),
//               if (_hasRoute && !_showSuggestions) ...[
//                 SlideTransition(
//                   position: Tween<Offset>(
//                     begin: const Offset(0, 0.3),
//                     end: Offset.zero,
//                   ).animate(_slideAnimation),
//                   child: FadeTransition(
//                     opacity: _slideAnimation,
//                     child: Column(
//                       children: [
//                         RouteInfoWidget(
//                           mode: modeInfo[selectedMode]!,
//                           selectedCity: selectedCity,
//                           routeDistanceKm: routeDistanceKm,
//                           routeDurationMin: routeDurationMin,
//                         ),
//                         PriceEditor(
//                           price: price,
//                           basePriceKm: basePriceKm,
//                           onTapPlus: () => adjustPrice(AppConfig.priceStep),
//                           onTapMinus: () => adjustPrice(-AppConfig.priceStep),
//                           mode: modeInfo[selectedMode]!,
//                           enabled: priceEditable,
//                         ),
//                         StartButton(
//                           tripState: tripState,
//                           modeInfo: modeInfo,
//                           selectedMode: selectedMode,
//                           pulseController: pulseController,
//                           price: price,
//                           onTapSearchingDriver: cancelSearch,
//                           onTapDriverFound: clearRoute,
//                           onTapStartTrip: startTrip,
//                           mode: modeInfo[selectedMode]!,
//                         ),
//                         const SizedBox(height: 24),
//                       ],
//                     ),
//                   ),
//                 ),
//               ],
//             ],
//           ),
//         );
//       },
//     );
//   }
// }

import 'package:drift_app/core/di/injection.dart';
import 'package:drift_app/features/map/data/models/mode_info.dart';
import 'package:drift_app/features/map/presentation/widgets/route_info.dart';
import 'package:drift_app/features/map/presentation/widgets/search_bar.dart';
import 'package:drift_app/features/trips/data/models/ride_active_trip_model.dart';
import 'package:drift_app/features/trips/domain/usecases/tart_trip_search_usecase.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/config/app_config.dart';
import '../../../../features/map/domain/entities/place_suggestion.dart';
import '../../../../features/trips/presentation/cubit/trip_cubit.dart';
import '../../../../shared/widgets/glass_container.dart';
import 'build_handle.dart';
import 'mode_tabs.dart';
import 'price_editor.dart';
import 'rider_active_trip_sheet.dart';
import 'searching_driver_widget.dart';
import 'suggestions_list.dart';

// enum TripMode { ride, cityToCity, delivery, takeMeOut }

// class TripBottomSheet extends StatefulWidget {
//   final LatLng? myLocation;
//   final Function(LatLng destination, String cityName) onDestinationSelected;
//   final VoidCallback onClear;
//   final void Function(String query) onSearchChanged;
//   final List<PlaceSuggestion> suggestions;
//   final bool isLoadingSearch;
//   final void Function(PlaceSuggestion) onSuggestionSelected;

//   const TripBottomSheet({
//     super.key,
//     required this.myLocation,
//     required this.onDestinationSelected,
//     required this.onClear,
//     required this.onSearchChanged,
//     required this.suggestions,
//     required this.isLoadingSearch,
//     required this.onSuggestionSelected,
//   });

//   @override
//   State<TripBottomSheet> createState() => TripBottomSheetState();
// }

// class TripBottomSheetState extends State<TripBottomSheet>
//     with TickerProviderStateMixin {
//   TripMode selectedMode = TripMode.ride;

//   final TextEditingController citySearchController = TextEditingController();
//   bool _showSuggestions = false;

//   String? selectedCity;
//   double price = 0;
//   double basePriceKm = AppConfig.priceRidePerKm;
//   double? routeDistanceKm;
//   double? routeDurationMin;
//   bool _hasRoute = false;
//   LatLng? _destinationLatLng;

//   late AnimationController pulseController;
//   late AnimationController _slideController;
//   late Animation<double> _slideAnimation;

//   late final TripCubit _tripCubit;

//   final DraggableScrollableController _sheetController =
//       DraggableScrollableController();

//   static const Map<TripMode, ModeInfo> modeInfo = {
//     TripMode.ride: ModeInfo(
//       icon: Icons.directions_car_rounded,
//       label: 'Ride',
//       color: Color(0xFF6C63FF),
//     ),
//     TripMode.cityToCity: ModeInfo(
//       icon: Icons.route_rounded,
//       label: 'City to City',
//       color: Color(0xFF00C9A7),
//     ),
//     TripMode.delivery: ModeInfo(
//       icon: Icons.delivery_dining_rounded,
//       label: 'Delivery',
//       color: Color(0xFFFF6B6B),
//     ),
//     TripMode.takeMeOut: ModeInfo(
//       icon: Icons.explore_rounded,
//       label: 'Take Me Out',
//       color: Color(0xFFFFBE0B),
//     ),
//   };

//   @override
//   void initState() {
//     super.initState();
//     pulseController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 900),
//     )..repeat(reverse: true);
//     _slideController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 400),
//     );
//     _slideAnimation = CurvedAnimation(
//       parent: _slideController,
//       curve: Curves.easeOutCubic,
//     );
//   }

//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
//     // TripCubit is provided by map_page via BlocProvider.value
//     _tripCubit = context.read<TripCubit>();
//   }

//   @override
//   void dispose() {
//     pulseController.dispose();
//     _slideController.dispose();
//     citySearchController.dispose();
//     // Do NOT close _tripCubit here — owned by map_page
//     super.dispose();
//   }

//   @override
//   void didUpdateWidget(TripBottomSheet old) {
//     super.didUpdateWidget(old);
//     if (widget.suggestions != old.suggestions) {
//       setState(() {
//         _showSuggestions = widget.suggestions.isNotEmpty;
//       });
//     }
//   }

//   void onSearchChanged(String value) {
//     widget.onSearchChanged(value);
//     if (value.trim().length < 2) {
//       setState(() => _showSuggestions = false);
//     }
//   }

//   void selectPlace(PlaceSuggestion place) {
//     setState(() {
//       selectedCity = place.shortName;
//       citySearchController.text = place.shortName;
//       _showSuggestions = false;
//       _destinationLatLng = LatLng(place.lat, place.lng);
//     });
//     widget.onSuggestionSelected(place);
//     widget.onDestinationSelected(LatLng(place.lat, place.lng), place.shortName);
//     _expandSheet();
//   }

//   void _expandSheet() {
//     _sheetController.animateTo(
//       0.55,
//       duration: const Duration(milliseconds: 350),
//       curve: Curves.easeOutCubic,
//     );
//   }

//   void updateRouteInfo(
//       {required double distanceKm, required double durationMin}) {
//     final base = _basePriceForMode(selectedMode);
//     setState(() {
//       routeDistanceKm = distanceKm;
//       routeDurationMin = durationMin;
//       basePriceKm = base;
//       price = (distanceKm * base).clamp(AppConfig.minPrice, AppConfig.maxPrice);
//       _hasRoute = true;
//     });
//     _slideController.forward(from: 0);
//   }

//   double _basePriceForMode(TripMode mode) => switch (mode) {
//         TripMode.ride => AppConfig.priceRidePerKm,
//         TripMode.cityToCity => AppConfig.priceCityPerKm,
//         TripMode.delivery => AppConfig.priceDeliveryPerKm,
//         TripMode.takeMeOut => AppConfig.priceTakeMeOutPerKm,
//       };

//   void clearRoute() {
//     setState(() {
//       _hasRoute = false;
//       selectedCity = null;
//       _destinationLatLng = null;
//       citySearchController.clear();
//       _showSuggestions = false;
//     });
//     _slideController.reverse();
//     _tripCubit.reset();
//     widget.onClear();
//   }

//   void adjustPrice(double delta) {
//     final tripState = _tripCubit.state;
//     if (tripState is! TripInitial && tripState is! TripError) return;
//     setState(() => price = (price + delta)
//         .clamp(AppConfig.minPriceAfterAdjust, AppConfig.maxPrice));
//   }

//   void startTrip() {
//     final user = FirebaseAuth.instance.currentUser;
//     if (user == null || widget.myLocation == null || _destinationLatLng == null)
//       return;

//     StartTripSearchUseCase(sl());

//     _tripCubit.createRideRequest(
//       userId: user.uid,
//       userName: user.displayName ?? 'User',
//       userPhoto: user.photoURL,
//       userLat: widget.myLocation!.latitude,
//       userLng: widget.myLocation!.longitude,
//       destLat: _destinationLatLng!.latitude,
//       destLng: _destinationLatLng!.longitude,
//       destinationName: selectedCity ?? '',
//       distanceKm: routeDistanceKm ?? 0,
//       durationMin: routeDurationMin ?? 0,
//       offeredPrice: price,
//       tripMode: selectedMode.name,
//     );

//     _expandSheet();
//   }

//   void prefillSearch(String cityName) {
//     setState(() {
//       selectedCity = cityName;
//       citySearchController.text = cityName;
//       _showSuggestions = false;
//     });
//   }

//   String get hintText => switch (selectedMode) {
//         TripMode.ride => 'Where to?',
//         TripMode.cityToCity => 'Destination city...',
//         TripMode.delivery => 'Delivery address...',
//         TripMode.takeMeOut => 'Surprise me... or pick a city',
//       };

//   @override
//   Widget build(BuildContext context) {
//     final colors = Theme.of(context).colorScheme;

//     return BlocConsumer<TripCubit, TripState>(
//       listener: (context, state) {
//         if (state is TripCancelled || state is TripCompleted) {
//           setState(() {
//             _hasRoute = false;
//             selectedCity = null;
//             _destinationLatLng = null;
//             citySearchController.clear();
//           });
//           _slideController.reverse();
//           widget.onClear();
//         }
//         if (state is TripError) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(
//               content: Text(state.message),
//               backgroundColor: Colors.red,
//               behavior: SnackBarBehavior.floating,
//             ),
//           );
//         }
//       },
//       builder: (context, tripState) {
//         // Show active trip sheet when driver accepted
//         if (tripState is TripDriverAccepted ||
//             tripState is TripDriverArrived ||
//             tripState is TripInProgress) {
//           final trip = _extractTrip(tripState);
//           if (trip != null) {
//             return Positioned(
//               bottom: 0,
//               left: 0,
//               right: 0,
//               child: RiderActiveTripSheet(
//                 trip: trip,
//                 onCancel: () => _tripCubit.cancelRequest(),
//                 tripState: tripState,
//               ),
//             );
//           }
//         }

//         if (tripState is TripCompleted) {
//           final trip = _extractTrip(tripState);
//           if (trip != null) {
//             return Positioned(
//               bottom: 0,
//               left: 0,
//               right: 0,
//               child: RiderActiveTripSheet(
//                 trip: trip,
//                 onCancel: clearRoute,
//                 tripState: tripState,
//               ),
//             );
//           }
//         }

//         return DraggableScrollableSheet(
//           controller: _sheetController,
//           initialChildSize: 0.22,
//           minChildSize: 0.14,
//           maxChildSize: 0.82,
//           snap: true,
//           snapSizes: const [0.22, 0.45, 0.82],
//           builder: (context, scrollController) {
//             return GlassContainer(
//               top: BorderSide(
//                   color: colors.onSurface.withOpacity(0.3), width: 1),
//               right: BorderSide(
//                   color: colors.onSurface.withOpacity(0.3), width: 1),
//               left: BorderSide(
//                   color: colors.onSurface.withOpacity(0.3), width: 1),
//               padding: const EdgeInsets.symmetric(horizontal: 0),
//               child: ListView(
//                 controller: scrollController,
//                 padding: EdgeInsets.zero,
//                 children: [
//                   const BuildHandle(),
//                   ModeTabs(
//                     modeInfo: modeInfo,
//                     selectedMode: selectedMode,
//                     enabled: tripState is TripInitial || tripState is TripError,
//                     onTap: (mode) {
//                       setState(() => selectedMode = mode);
//                       if (_hasRoute && routeDistanceKm != null) {
//                         updateRouteInfo(
//                           distanceKm: routeDistanceKm!,
//                           durationMin: routeDurationMin ?? 0,
//                         );
//                       }
//                     },
//                   ),
//                   const SizedBox(height: 12),
//                   SearchBarWidget(
//                     controller: citySearchController,
//                     loadingSearch: widget.isLoadingSearch,
//                     hintText: hintText,
//                     selectedCity: selectedCity,
//                     onChanged: onSearchChanged,
//                     onPressed: clearRoute,
//                   ),
//                   if (_showSuggestions && widget.suggestions.isNotEmpty)
//                     SuggestionsList(
//                       suggestions: widget.suggestions,
//                       onTap: selectPlace,
//                     ),
//                   if (_hasRoute && !_showSuggestions) ...[
//                     SlideTransition(
//                       position: Tween<Offset>(
//                         begin: const Offset(0, 0.3),
//                         end: Offset.zero,
//                       ).animate(_slideAnimation),
//                       child: FadeTransition(
//                         opacity: _slideAnimation,
//                         child: Column(
//                           children: [
//                             RouteInfoWidget(
//                               mode: modeInfo[selectedMode]!,
//                               selectedCity: selectedCity,
//                               routeDistanceKm: routeDistanceKm,
//                               routeDurationMin: routeDurationMin,
//                             ),
//                             PriceEditor(
//                               price: price,
//                               basePriceKm: basePriceKm,
//                               onTapPlus: () => adjustPrice(AppConfig.priceStep),
//                               onTapMinus: () =>
//                                   adjustPrice(-AppConfig.priceStep),
//                               mode: modeInfo[selectedMode]!,
//                               enabled: tripState is TripInitial ||
//                                   tripState is TripError,
//                             ),
//                             if (tripState is TripSearching ||
//                                 tripState is TripLoading)
//                               SearchingDriverWidget(
//                                 pulseController: pulseController,
//                                 price: price,
//                                 mode: modeInfo[selectedMode]!,
//                                 isLoading: tripState is TripLoading,
//                                 onCancel: () => _tripCubit.cancelRequest(),
//                               )
//                             else
//                               _StartTripButton(
//                                 mode: modeInfo[selectedMode]!,
//                                 onTap: startTrip,
//                               ),
//                             const SizedBox(height: 24),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ],
//                 ],
//               ),
//             );
//           },
//         );
//       },
//     );
//   }

//   RiderActiveTripModel? _extractTrip(TripState state) {
//     if (state is TripDriverAccepted) return state.trip;
//     if (state is TripDriverArrived) return state.trip;
//     if (state is TripInProgress) return state.trip;
//     if (state is TripCompleted) return state.trip;
//     return null;
//   }
// }

// class _StartTripButton extends StatelessWidget {
//   final ModeInfo mode;
//   final VoidCallback onTap;
//   const _StartTripButton({required this.mode, required this.onTap});

//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
//       child: GestureDetector(
//         onTap: onTap,
//         child: Container(
//           width: double.infinity,
//           padding: const EdgeInsets.symmetric(vertical: 17),
//           decoration: BoxDecoration(
//             gradient: LinearGradient(
//               colors: [mode.color, mode.color.withOpacity(0.75)],
//               begin: Alignment.centerLeft,
//               end: Alignment.centerRight,
//             ),
//             borderRadius: BorderRadius.circular(18),
//             boxShadow: [
//               BoxShadow(
//                 color: mode.color.withOpacity(0.4),
//                 blurRadius: 20,
//                 offset: const Offset(0, 6),
//               ),
//             ],
//           ),
//           child: const Row(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Icon(Icons.local_taxi_rounded, color: Colors.white, size: 22),
//               SizedBox(width: 10),
//               Text(
//                 'Start Trip',
//                 style: TextStyle(
//                   color: Colors.white,
//                   fontSize: 17,
//                   fontWeight: FontWeight.w800,
//                   letterSpacing: 0.3,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

enum TripMode { ride, cityToCity, delivery, takeMeOut }
 
class TripBottomSheet extends StatefulWidget {
  final LatLng? myLocation;
  final Function(LatLng destination, String cityName) onDestinationSelected;
  final VoidCallback onClear;
  final void Function(String query) onSearchChanged;
  final List<PlaceSuggestion> suggestions;
  final bool isLoadingSearch;
  final void Function(PlaceSuggestion) onSuggestionSelected;
 
  const TripBottomSheet({
    super.key,
    required this.myLocation,
    required this.onDestinationSelected,
    required this.onClear,
    required this.onSearchChanged,
    required this.suggestions,
    required this.isLoadingSearch,
    required this.onSuggestionSelected,
  });
 
  @override
  State<TripBottomSheet> createState() => TripBottomSheetState();
}
 
class TripBottomSheetState extends State<TripBottomSheet>
    with TickerProviderStateMixin {
  TripMode selectedMode = TripMode.ride;
 
  final TextEditingController citySearchController = TextEditingController();
  bool _showSuggestions = false;
 
  String? selectedCity;
  double price = 0;
  double basePriceKm = AppConfig.priceRidePerKm;
  double? routeDistanceKm;
  double? routeDurationMin;
  bool _hasRoute = false;
  LatLng? _destinationLatLng;
 
  late AnimationController pulseController;
  late AnimationController _slideController;
  late Animation<double> _slideAnimation;
 
  late final TripCubit _tripCubit;
 
  final DraggableScrollableController _sheetController =
      DraggableScrollableController();
 
  static const Map<TripMode, ModeInfo> modeInfo = {
    TripMode.ride: ModeInfo(
      icon: Icons.directions_car_rounded,
      label: 'Ride',
      color: Color(0xFF6C63FF),
    ),
    TripMode.cityToCity: ModeInfo(
      icon: Icons.route_rounded,
      label: 'City to City',
      color: Color(0xFF00C9A7),
    ),
    TripMode.delivery: ModeInfo(
      icon: Icons.delivery_dining_rounded,
      label: 'Delivery',
      color: Color(0xFFFF6B6B),
    ),
    TripMode.takeMeOut: ModeInfo(
      icon: Icons.explore_rounded,
      label: 'Take Me Out',
      color: Color(0xFFFFBE0B),
    ),
  };
 
  @override
  void initState() {
    super.initState();
    pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _slideAnimation = CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    );
  }
 
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // TripCubit is provided by map_page via BlocProvider.value
    _tripCubit = context.read<TripCubit>();
  }
 
  @override
  void dispose() {
    pulseController.dispose();
    _slideController.dispose();
    citySearchController.dispose();
    // Do NOT close _tripCubit here — owned by map_page
    super.dispose();
  }
 
  @override
  void didUpdateWidget(TripBottomSheet old) {
    super.didUpdateWidget(old);
    if (widget.suggestions != old.suggestions) {
      setState(() {
        _showSuggestions = widget.suggestions.isNotEmpty;
      });
    }
  }
 
  void onSearchChanged(String value) {
    widget.onSearchChanged(value);
    if (value.trim().length < 2) {
      setState(() => _showSuggestions = false);
    }
  }
 
  void selectPlace(PlaceSuggestion place) {
    setState(() {
      selectedCity = place.shortName;
      citySearchController.text = place.shortName;
      _showSuggestions = false;
      _destinationLatLng = LatLng(place.lat, place.lng);
    });
    widget.onSuggestionSelected(place);
    widget.onDestinationSelected(LatLng(place.lat, place.lng), place.shortName);
    _expandSheet();
  }
 
  void _expandSheet() {
    _sheetController.animateTo(
      0.55,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }
 
  void updateRouteInfo(
      {required double distanceKm, required double durationMin}) {
    final base = _basePriceForMode(selectedMode);
    setState(() {
      routeDistanceKm = distanceKm;
      routeDurationMin = durationMin;
      basePriceKm = base;
      price = (distanceKm * base).clamp(AppConfig.minPrice, AppConfig.maxPrice);
      _hasRoute = true;
    });
    _slideController.forward(from: 0);
  }
 
  double _basePriceForMode(TripMode mode) => switch (mode) {
        TripMode.ride => AppConfig.priceRidePerKm,
        TripMode.cityToCity => AppConfig.priceCityPerKm,
        TripMode.delivery => AppConfig.priceDeliveryPerKm,
        TripMode.takeMeOut => AppConfig.priceTakeMeOutPerKm,
      };
 
  void clearRoute() {
    setState(() {
      _hasRoute = false;
      selectedCity = null;
      _destinationLatLng = null;
      citySearchController.clear();
      _showSuggestions = false;
    });
    _slideController.reverse();
    _tripCubit.reset();
    widget.onClear();
  }
 
  void adjustPrice(double delta) {
    final tripState = _tripCubit.state;
    if (tripState is! TripInitial && tripState is! TripError) return;
    setState(() => price =
        (price + delta).clamp(AppConfig.minPriceAfterAdjust, AppConfig.maxPrice));
  }
 
  void startTrip() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || widget.myLocation == null || _destinationLatLng == null)
      return;
 
    _tripCubit.createRideRequest(
      userId: user.uid,
      userName: user.displayName ?? 'User',
      userPhoto: user.photoURL,
      userLat: widget.myLocation!.latitude,
      userLng: widget.myLocation!.longitude,
      destLat: _destinationLatLng!.latitude,
      destLng: _destinationLatLng!.longitude,
      destinationName: selectedCity ?? '',
      distanceKm: routeDistanceKm ?? 0,
      durationMin: routeDurationMin ?? 0,
      offeredPrice: price,
      tripMode: selectedMode.name,
    );
    _expandSheet();
  }
 
  void prefillSearch(String cityName) {
    setState(() {
      selectedCity = cityName;
      citySearchController.text = cityName;
      _showSuggestions = false;
    });
  }
 
  String get hintText => switch (selectedMode) {
        TripMode.ride => 'Where to?',
        TripMode.cityToCity => 'Destination city...',
        TripMode.delivery => 'Delivery address...',
        TripMode.takeMeOut => 'Surprise me... or pick a city',
      };
 
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
 
    return BlocConsumer<TripCubit, TripState>(
        listener: (context, state) {
          if (state is TripCancelled || state is TripCompleted) {
            setState(() {
              _hasRoute = false;
              selectedCity = null;
              _destinationLatLng = null;
              citySearchController.clear();
            });
            _slideController.reverse();
            widget.onClear();
          }
          if (state is TripError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        },
        builder: (context, tripState) {
          // Show active trip sheet when driver accepted
          if (tripState is TripDriverAccepted ||
              tripState is TripDriverArrived ||
              tripState is TripInProgress) {
            final trip = _extractTrip(tripState);
            if (trip != null) {
              return Align(
                alignment: Alignment.bottomCenter,
                child: RiderActiveTripSheet(
                  trip: trip,
                  onCancel: () => _tripCubit.cancelRequest(),
                  tripState: tripState,
                ),
              );
            }
          }
 
          if (tripState is TripCompleted) {
            final trip = _extractTrip(tripState);
            if (trip != null) {
              return Align(
                alignment: Alignment.bottomCenter,
                child: RiderActiveTripSheet(
                  trip: trip,
                  onCancel: clearRoute,
                  tripState: tripState,
                ),
              );
            }
          }
 
          return DraggableScrollableSheet(
            controller: _sheetController,
            initialChildSize: 0.22,
            minChildSize: 0.14,
            maxChildSize: 0.82,
            snap: true,
            snapSizes: const [0.22, 0.45, 0.82],
            builder: (context, scrollController) {
              return GlassContainer(
                top: BorderSide(
                    color: colors.onSurface.withOpacity(0.3), width: 1),
                right: BorderSide(
                    color: colors.onSurface.withOpacity(0.3), width: 1),
                left: BorderSide(
                    color: colors.onSurface.withOpacity(0.3), width: 1),
                padding: const EdgeInsets.symmetric(horizontal: 0),
                child: ListView(
                  controller: scrollController,
                  padding: EdgeInsets.zero,
                  children: [
                    const BuildHandle(),
                    ModeTabs(
                      modeInfo: modeInfo,
                      selectedMode: selectedMode,
                      enabled: tripState is TripInitial || tripState is TripError,
                      onTap: (mode) {
                        setState(() => selectedMode = mode);
                        if (_hasRoute && routeDistanceKm != null) {
                          updateRouteInfo(
                            distanceKm: routeDistanceKm!,
                            durationMin: routeDurationMin ?? 0,
                          );
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    SearchBarWidget(
                      controller: citySearchController,
                      loadingSearch: widget.isLoadingSearch,
                      hintText: hintText,
                      selectedCity: selectedCity,
                      onChanged: onSearchChanged,
                      onPressed: clearRoute,
                    ),
                    if (_showSuggestions && widget.suggestions.isNotEmpty)
                      SuggestionsList(
                        suggestions: widget.suggestions,
                        onTap: selectPlace,
                      ),
                    if (_hasRoute && !_showSuggestions) ...[
                      SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.3),
                          end: Offset.zero,
                        ).animate(_slideAnimation),
                        child: FadeTransition(
                          opacity: _slideAnimation,
                          child: Column(
                            children: [
                              RouteInfoWidget(
                                mode: modeInfo[selectedMode]!,
                                selectedCity: selectedCity,
                                routeDistanceKm: routeDistanceKm,
                                routeDurationMin: routeDurationMin,
                              ),
                              PriceEditor(
                                price: price,
                                basePriceKm: basePriceKm,
                                onTapPlus: () => adjustPrice(AppConfig.priceStep),
                                onTapMinus: () =>
                                    adjustPrice(-AppConfig.priceStep),
                                mode: modeInfo[selectedMode]!,
                                enabled: tripState is TripInitial ||
                                    tripState is TripError,
                              ),
                              if (tripState is TripSearching ||
                                  tripState is TripLoading)
                                SearchingDriverWidget(
                                  pulseController: pulseController,
                                  price: price,
                                  mode: modeInfo[selectedMode]!,
                                  isLoading: tripState is TripLoading,
                                  onCancel: () => _tripCubit.cancelRequest(),
                                )
                              else
                                _StartTripButton(
                                  mode: modeInfo[selectedMode]!,
                                  onTap: startTrip,
                                ),
                              const SizedBox(height: 24),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          );
        },
      );
  }
 
  RiderActiveTripModel? _extractTrip(TripState state) {
    if (state is TripDriverAccepted) return state.trip;
    if (state is TripDriverArrived) return state.trip;
    if (state is TripInProgress) return state.trip;
    if (state is TripCompleted) return state.trip;
    return null;
  }
}
 
class _StartTripButton extends StatelessWidget {
  final ModeInfo mode;
  final VoidCallback onTap;
  const _StartTripButton({required this.mode, required this.onTap});
 
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 17),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [mode.color, mode.color.withOpacity(0.75)],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: mode.color.withOpacity(0.4),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.local_taxi_rounded, color: Colors.white, size: 22),
              SizedBox(width: 10),
              Text(
                'Start Trip',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}