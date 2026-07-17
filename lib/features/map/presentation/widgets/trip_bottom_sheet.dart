import 'package:drift_app/features/map/data/models/mode_info.dart';
import 'package:drift_app/features/map/presentation/widgets/route_info.dart';
import 'package:drift_app/features/map/presentation/widgets/search_bar.dart';
import 'package:drift_app/features/map/presentation/widgets/start_button.dart';
import 'package:drift_app/features/trips/data/models/ride_active_trip_model.dart';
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

enum TripMode { ride, cityToCity, delivery, takeMeOut }

class TripBottomSheet extends StatefulWidget {
  final LatLng? myLocation;
  final Function(LatLng destination, String cityName) onDestinationSelected;
  final VoidCallback onClear;
  final void Function(String query) onSearchChanged;
  final List<PlaceSuggestion> suggestions;
  final bool isLoadingSearch;
  final void Function(PlaceSuggestion) onSuggestionSelected;
  final LatLng? destination;

  const TripBottomSheet(
      {super.key,
      required this.myLocation,
      required this.onDestinationSelected,
      required this.onClear,
      required this.onSearchChanged,
      required this.suggestions,
      required this.isLoadingSearch,
      required this.onSuggestionSelected,
      required this.destination});

  @override
  State<TripBottomSheet> createState() => TripBottomSheetState();
}

class TripBottomSheetState extends State<TripBottomSheet>
    with TickerProviderStateMixin {
  TripMode selectedMode = TripMode.ride;

  final TextEditingController citySearchController = TextEditingController();
  bool _showSuggestions = false;

  /// The rider-facing label shown in the search bar. This may be a custom
  /// label (e.g. a saved location's name) and is never sent to Firestore
  /// as the destination name.
  String? selectedCity;

  /// The real, resolved destination address. This is always what gets
  /// submitted with the ride request so the driver sees the actual
  /// address/place name, never a rider-defined custom label or a generic
  /// placeholder.
  String? destinationActualAddress;

  double price = 0;
  double basePriceKm = AppConfig.priceRidePerKm;
  double? routeDistanceKm;
  double? routeDurationMin;
  bool _hasRoute = false;
  late AnimationController pulseController;
  late AnimationController _slideController;
  late Animation<double> _slideAnimation;
  TripCubit get _tripCubit => context.read<TripCubit>();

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
  void dispose() {
    pulseController.dispose();
    _slideController.dispose();
    citySearchController.dispose();
    // Do NOT close _tripCubit here — owned by map_page
    super.dispose();
  }

  @override
  // ignore: avoid_renaming_method_parameters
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
      // displayName from geocoding is the real, full address — always
      // prefer it as the actual destination address.
      destinationActualAddress = place.displayName.trim().isNotEmpty
          ? place.displayName
          : place.shortName;
      citySearchController.text = place.shortName;
      _showSuggestions = false;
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
      destinationActualAddress = null;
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
    setState(() => price = (price + delta)
        .clamp(AppConfig.minPriceAfterAdjust, AppConfig.maxPrice));
  }

  Future<void> startTrip() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null ||
        widget.myLocation == null ||
        widget.destination == null) {
      return;
    }

    // The driver must always see the real, resolved destination address.
    // Never fall back to the rider's custom label or a generic placeholder
    // — if no real address was resolved, fall back to coordinates.
    final resolvedDestinationName = (destinationActualAddress != null &&
            destinationActualAddress!.trim().isNotEmpty)
        ? destinationActualAddress!
        : '${widget.destination!.latitude.toStringAsFixed(5)}, '
            '${widget.destination!.longitude.toStringAsFixed(5)}';

    await _tripCubit.createRideRequest(
      userId: user.uid,
      userName: user.displayName ?? 'User',
      userPhoto: user.photoURL,
      userLat: widget.myLocation!.latitude,
      userLng: widget.myLocation!.longitude,
      destLat: widget.destination!.latitude,
      destLng: widget.destination!.longitude,
      destinationName: resolvedDestinationName,
      distanceKm: routeDistanceKm ?? 0,
      durationMin: routeDurationMin ?? 0,
      offeredPrice: price,
      tripMode: selectedMode.name,
    );

    _expandSheet();
  }

  /// Prefills the rider-facing search bar. [cityName] is what the rider
  /// sees (may be a custom label such as a saved location's name).
  /// [actualAddress], when provided, is the real resolved address that
  /// will be submitted with the ride request; if omitted, [cityName] is
  /// used for both.
  void prefillSearch(String cityName, {String? actualAddress}) {
    setState(() {
      selectedCity = cityName;
      destinationActualAddress = actualAddress ?? cityName;
      citySearchController.text = cityName;
      _showSuggestions = false;
    });
  }

  Future<void> _confirmAndCancel() async {
    final colors = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: colors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          'Cancel trip?',
          style: TextStyle(
              color: colors.onSurface,
              fontFamily: AppConfig.fontFamily,
              fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Are you sure you want to cancel this trip?',
          style: TextStyle(
              color: colors.onSurface.withOpacity(0.7),
              fontFamily: AppConfig.fontFamily),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('No',
                style: TextStyle(
                    color: colors.onSurface, fontFamily: AppConfig.fontFamily)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Yes, Cancel',
                style: TextStyle(
                    color: Colors.redAccent, fontFamily: AppConfig.fontFamily)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _tripCubit.cancelRequest();
    }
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
            destinationActualAddress = null;
            citySearchController.clear();
          });
          _slideController.reverse();
          widget.onClear();
          if (state is TripCancelled) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Trip cancelled successfully'),
                backgroundColor: Colors.redAccent,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            );
          }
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
                onCancel: _confirmAndCancel,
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
                                onCancel: _confirmAndCancel,
                              )
                            else
                              StartTripButton(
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
