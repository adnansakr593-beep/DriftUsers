# Feature Checklist

## User App (drift_app)
| Feature | Status | Notes |
|---|---|---|
| Email/Password Sign In | ✅ | AuthCubit, SignInPage |
| Email/Password Sign Up | ✅ | AuthCubit, SignUpPage |
| Google Sign In | ✅ | GoogleAuthCubit, SignInPage |
| Forgot Password | ✅ | ForgotPasswordCubit, ForgotPasswordPage |
| Auth State Persistence | ✅ | AuthWrapper streams authStateChanges |
| Logout with Presence | ✅ | map_drawer_logout.dart |
| Map (OpenStreetMap) | ✅ | FlutterMap, CartoCDN tiles |
| GPS Location | ✅ | LocationService, Geolocator |
| Dark/Light Map Tiles | ✅ | ThemeCubit + tile URL swap |
| Search Destination | ✅ | Nominatim API, GeocodingDataSource |
| Search Suggestions | ✅ | SuggestionsList widget |
| Route Drawing (OSRM) | ✅ | RoutingDataSource, PolylineLayer |
| Straight-line Fallback | ✅ | RoutingDataSource fallback |
| Trip Modes (4 types) | ✅ | ModeTabs, TripBottomSheet |
| Price Editor | ✅ | PriceEditor widget |
| Searching Driver UI | ✅ | SearchingDriverWidget (timer sim) |
| Driver Found UI | ✅ | DriverFoundWidget (mock data) |
| Firestore Ride Request | ❌ | TripCubit exists, not connected to UI |
| Rider Active Trip View | ❌ | Not implemented |
| Rider Sees Driver on Map | ❌ | Not implemented |
| Saved Locations | ✅ | Full CRUD, Firestore stream |
| Saved Location Mini Cards | ✅ | MiniCard with auto-icons |
| Add Location (Search) | ✅ | Nominatim search in sheet |
| Add Location (Map Pick) | ✅ | Tap map to pick |
| Edit Saved Location | ✅ | EditLocationPage |
| Delete Saved Location | ✅ | Confirmation dialog |
| Profile Photo Upload | ✅ | ImgBB CDN upload |
| Display Name Edit | ✅ | Inline edit in drawer |
| Theme Toggle | ✅ | ThemeCubit, SharedPreferences |
| Trip History UI | 🟡 | Page exists, no Firestore data |
| FCM Notifications | ❌ | Service exists, not initialized |
| Remote Config | ❌ | Service exists, not initialized |
| Crashlytics | ❌ | Service exists, not initialized |
| Presence (online/offline) | ✅ | PresenceService, AppLifecycle |
| App Lifecycle Handling | ✅ | AuthWrapper WidgetsBindingObserver |

## Driver App (drift_driver)
| Feature | Status | Notes |
|---|---|---|
| Driver Sign In | ✅ | DriverAuthCubit, DriverSigninPage |
| Driver Registration | ✅ | DriverRegisterPage with vehicle info |
| Complete Profile | ✅ | CompleteProfilePage |
| Driver Forgot Password | ✅ | ForgotPassCubit, DriverForgotPassPage |
| Auth State Persistence | ✅ | _DriverAuthWrapper |
| Driver Logout | ✅ | driver_logout_handler.dart |
| Map (OpenStreetMap) | ✅ | FlutterMap with driver markers |
| GPS Broadcasting | ✅ | DriverStatusCubit location stream |
| Online/Offline Toggle | ✅ | DriverStatusToggle widget |
| Ride Request Stream | ✅ | RideRequestsCubit, Firestore stream |
| 15km Radius Filter | ✅ | Client-side in RideRequestsCubit |
| Ride Request Card | ✅ | RideRequestCard with Accept/Decline |
| Accept Request (Atomic) | ✅ | Firestore transaction in datasource |
| Decline Request | ✅ | Local _dismissedIds set |
| Route to Rider | ✅ | OSRM route drawn on accept |
| Active Trip Sheet | ✅ | ActiveTripSheet with lifecycle buttons |
| I've Arrived Button | ✅ | ActiveTripCubit.markArrived() |
| Start Trip Button | ✅ | ActiveTripCubit.startTrip() |
| Complete Trip Button | ✅ | ActiveTripCubit.completeTrip() + earnings |
| Cancel Trip | ✅ | Cancel button + confirmation dialog |
| Real-time Trip Stream | ✅ | activeTripStream in ActiveTripCubit |
| Driver Location → Trip | ✅ | GPS stream → trips/{id}.driverLocation |
| Earnings Page | ✅ | EarningsPage with stats + trip list |
| Earnings Real-time | ✅ | EarningsCubit dual Firestore streams |
| Driver Profile Photo | ✅ | ImgBB CDN upload |
| Driver Name Edit | ✅ | Inline edit in drawer |
| Dark/Light Theme | ✅ | DriverThemeCubit |
| Driver App Lifecycle | ✅ | _DriverAuthWrapper WidgetsBindingObserver |
| FCM Notifications | ❌ | Not initialized |
