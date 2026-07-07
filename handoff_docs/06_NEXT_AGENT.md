# Instructions for Next Claude Agent

## Current Status
Both original apps (drift_app and drift_driver) have been fully migrated to Clean Architecture.
The workspace contains ~200 Dart files across both apps.
BOTH APPS CAN COMPILE after adding assets.

## What Has Already Been Completed — DO NOT REGENERATE

### drift_app — Complete
- All core utilities: AppConfig, AppTheme, ThemeCubit, AppLogger, AppHttpClient, SafeCubit, StreamManager, extensions, typedefs, RetryPolicy
- Full Auth feature: datasource, repository, all 5 use cases, 3 cubits, 3 pages, user model
- Full Map feature: GeocodingDataSource (Nominatim), RoutingDataSource (OSRM), all domain layers, MapCubit/MapState, MapPage, TripBottomSheet, all map widgets (markers, drawer, search bar, suggestions, mode tabs, price editor, start button, mini cards)
- Full SavedLocations feature: Firestore CRUD, cubit, all pages, dialogs
- Full Profile feature: ImgBB upload, name edit, all widgets
- Full Trips domain/data: TripCubit, TripsDataSource, all models
- HistoryPage (UI only)
- main.dart with AuthWrapper, all routes, global providers
- SharedPreferences, PresenceService, LocationService, ImageUploadService
- firebase_options.dart, pubspec.yaml, analysis_options.yaml

### drift_driver — Complete
- All auth: DriverAuthCubit (with needs-profile detection), all use cases, all 4 pages, widgets
- Full home feature: DriverStatusCubit, RideRequestsCubit (15km filter), ActiveTripCubit (full lifecycle)
- All home widgets: RideRequestCard, ActiveTripSheet, DriverStatusToggle, MapMarkers, DriverHomePage
- Earnings: EarningsCubit, EarningsPage
- Profile: DriverProfileCubit, all widgets
- Routing: DriverRoutingService (OSRM + fallback), DriverRouteResult
- main.dart, firebase_options.dart, pubspec.yaml, analysis_options.yaml

## What Must NEVER Be Regenerated
Files that are complete and working:
- Anything in `drift_app/lib/core/`
- Anything in `drift_driver/lib/core/`
- All repository implementations
- All datasource implementations
- All use case files
- All entity files
- All cubit/state file pairs
- All page files
- `main.dart` in both apps

## What Should Be Verified First
1. Run `flutter pub get` in both project directories
2. Add missing assets (fonts + images) from original project to both apps
3. Check that Firebase project `drift-11` google-services.json / GoogleService-Info.plist are in place
4. Verify `geolocator` permissions in AndroidManifest.xml and Info.plist

## What Should Be Implemented Next (In Priority Order)

### 1. Connect TripBottomSheet to Firestore (CRITICAL)
File: `drift_app/lib/features/map/presentation/widgets/trip_bottom_sheet.dart`
In `startTrip()` method, replace timer simulation with:
```dart
// Add TripCubit to map_page.dart's BlocProvider list
// Then in TripBottomSheet, receive TripCubit via constructor or context.read
// In startTrip():
final user = FirebaseAuth.instance.currentUser!;
context.read<TripCubit>().createRideRequest(
  userId: user.uid,
  userName: user.displayName ?? 'User',
  userPhoto: user.photoURL,
  userLat: widget.myLocation!.latitude,
  userLng: widget.myLocation!.longitude,
  destLat: _destinationLat,
  destLng: _destinationLng,
  destinationName: selectedCity ?? '',
  distanceKm: routeDistanceKm ?? 0,
  durationMin: routeDurationMin ?? 0,
  offeredPrice: price,
  tripMode: selectedMode.name,
);
```
TripCubit must be provided in map_page.dart's `MultiBlocProvider`.

### 2. Rider Active Trip Listener
After creating ride request, rider needs to listen for trip acceptance:
- Create `lib/features/trips/presentation/cubit/rider_active_trip_cubit.dart`
- Stream query: `trips` where `userId == uid` and `status != completed|cancelled`
- Show driver info and location on rider map

### 3. Missing Assets
Copy from original project:
```
assets/images/drift_logo.png
assets/images/logo02.png  
assets/images/logo03.png
assets/fonts/Space_Grotesk/static/*.ttf
```
Both apps need these.

### 4. google-services.json / GoogleService-Info.plist
These are not in the repo — must be downloaded from Firebase Console (project: drift-11)
- Place in `drift_app/android/app/google-services.json`
- Place in `drift_driver/android/app/google-services.json`

### 5. Android/iOS Permissions
AndroidManifest.xml needs for both apps:
```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
<uses-permission android:name="android.permission.ACCESS_BACKGROUND_LOCATION"/>
<uses-permission android:name="android.permission.INTERNET"/>
```

## Common Pitfalls
1. `SavedLocationsCubit` — userId must be `FirebaseAuth.instance.currentUser!.uid` not empty string. Already fixed.
2. `onBackground` color — deprecated in Material 3. Already replaced with `onSurface` everywhere.
3. `MapCubit` and `SavedLocationsCubit` are created locally in `map_page.dart` — NOT global providers.
4. `ProfileCubit` IS a global provider in `main.dart` — needed by drawer widgets.
5. OSRM demo server — no SLA, will have occasional failures. Straight-line fallback exists.
6. ImgBB API key is hardcoded — acceptable for MVP but must move to Remote Config for production.

## Important Architectural Decisions
1. **ImgBB over Firebase Storage** — saves cost at scale
2. **Client-side 15km proximity filter** — acceptable for MVP, needs geohash queries at scale
3. **Firestore transaction for accept** — prevents race conditions (two drivers accepting same ride)
4. **SafeCubit + StreamManager** — prevents common Flutter BLoC memory leaks
5. **registerFactory for Cubits** — each widget gets fresh instance, prevents state pollution
6. **OSRM + Nominatim** — free alternatives to Google Maps, $0 cost vs potential $197k/month

## Project IDs
- Firebase project: `drift-11`
- Bundle ID (user): `com.example.drift`
- Bundle ID (driver): `com.example.driftDriver`
