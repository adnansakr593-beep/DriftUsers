# Migration Status

## Completed (✅)

### User App (drift_app)
- Core: AppConfig, AppTheme, ThemeCubit, AppLogger, AppHttpClient, RetryPolicy, extensions, SafeCubit, StreamManager
- Auth: Full email/password, Google Sign-In, forgot password, AuthCubit, GoogleAuthCubit, ForgotPasswordCubit
- Auth pages: SignInPage, SignUpPage, ForgotPasswordPage
- Map: MapCubit, MapState, GeocodingDataSource (Nominatim), RoutingDataSource (OSRM), all domain layers
- Map page: Full FlutterMap with dark/light tiles, GPS, route drawing, markers
- TripBottomSheet: All 4 modes, price editor, mode tabs, suggestions, searching/found UI (timer simulation)
- Saved Locations: Full CRUD, Firestore stream, add/edit/delete pages and dialogs
- Profile: Photo upload (ImgBB), name edit, BuildProfilePic, BuildNameSection, ShowUserInfo
- Trips: TripCubit, TripsDataSource (Firestore write), RideRequestModel, TripModel
- History: Page with filter UI (no Firestore data yet)
- Presence: PresenceService, AppLifecycle observer in main.dart
- Theme: ThemeCubit with SharedPreferences persistence
- DI: Complete injection.dart with all registrations
- main.dart: AuthWrapper, route map, MultiBlocProvider

### Driver App (drift_driver)
- Auth: DriverAuthCubit, DriverAuthDataSource, all use cases, ForgotPassCubit
- Auth pages: SignIn, Register, CompleteProfile, ForgotPass
- Home: DriverStatusCubit (online/offline + GPS), RideRequestsCubit (stream + 15km filter), ActiveTripCubit (full lifecycle)
- RideRequestCard: Full UI with accept/decline
- ActiveTripSheet: Full trip lifecycle buttons
- DriverStatusToggle: Animated online/offline toggle
- DriverHomePage: Map + drawer + requests list + active trip sheet
- Earnings: EarningsCubit, EarningsPage with stats + history
- Profile: DriverProfileCubit, name/photo edit
- Routing: DriverRoutingService (OSRM + straight-line fallback)
- DI: Complete driver_injection.dart
- main.dart: _DriverAuthWrapper, all routes, MultiBlocProvider

## Partially Completed (🟡)

### Rider-side trip after acceptance
- TripBottomSheet "Start Trip" uses timer simulation, NOT connected to Firestore
- `TripCubit.createRideRequest()` exists but not called from TripBottomSheet
- Rider cannot see driver on map after acceptance

### History Page
- UI with filter buttons exists
- No Firestore query for past trips

## Missing (❌)

### 1. TripBottomSheet → Firestore connection
**File to modify**: `lib/features/map/presentation/widgets/trip_bottom_sheet.dart`
**What**: Call `context.read<TripCubit>().createRideRequest(...)` in `startTrip()` method
**Depends on**: `TripCubit` must be provided in `map_page.dart` via BlocProvider
**Priority**: CRITICAL

### 2. Rider active trip listener
**Files to create**:
- `lib/features/trips/presentation/cubit/rider_active_trip_cubit.dart`
- `lib/features/trips/presentation/widgets/rider_active_trip_sheet.dart`
**What**: Stream `trips` where `userId == uid` and `status != completed`, show driver location on map
**Priority**: CRITICAL

### 3. Real driver location on rider map
**What**: After trip acceptance, rider map should show driver marker updating in real-time from `trips/{id}.driverLocation`
**Priority**: HIGH

### 4. Trip History from Firestore (Rider)
**File to modify**: `lib/features/trips/presentation/pages/history_page.dart`
**What**: Add Firestore stream for `trips` where `userId == uid` and `status == completed`
**Priority**: MEDIUM

### 5. FCM Initialization
**Files to modify**: `lib/main.dart`, `drift_driver/lib/main.dart`
**What**: Call `FcmService.initialize()` before runApp
**Missing dep**: `firebase_messaging`, `flutter_local_notifications` in pubspec
**Priority**: MEDIUM

### 6. Remote Config
**Files to modify**: `lib/main.dart`
**What**: Initialize and use remote prices instead of AppConfig hardcoded values
**Priority**: LOW

### 7. Post-trip Rating UI
**Priority**: LOW

### 8. Cloud Functions Deployment
**Not a code issue** — functions need to be deployed to Firebase
**Priority**: HIGH for production security
