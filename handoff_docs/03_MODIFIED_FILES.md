# Modified Files

## drift_app

### lib/main.dart
**Changed**: Added `TripCubit` and `MapCubit` imports (then removed global providers — these are created locally in map_page). Added `PresenceService` import. Removed `SavedLocationsCubit` from global providers (map_page creates it locally). Kept `ProfileCubit` in global provider since drawer widgets need it.

### lib/features/auth/presentation/cubit/driver_auth_cubit.dart (driver app)
**Changed**: Added `DriverAuthRepository?` optional param to check if driver document exists on sign-in. If doc doesn't exist → emit `DriverAuthNeedsProfile`. Required updating DI registration to pass repository.

### lib/features/map/presentation/widgets/map_drawer.dart
**Changed**: Fixed broken import paths — removed incorrect `../../presentation/` prefix, removed non-existent `ProfilePage` import, corrected `HistoryPage` import path.

### lib/features/map/presentation/widgets/map_drawer_logout.dart
**Changed**: Replaced `sl<AuthCubit>().signOut()` with `FirebaseAuth.instance.signOut()` directly (factory cubit = new instance, not the signed-in one). Removed unused `flutter_bloc`, `injection.dart`, and `AuthCubit` imports.

### lib/features/saved_locations/presentation/widgets/saved_location_options_dialog.dart
**Changed**: Fixed hardcoded `''` userId in `cubit.delete()` and `cubit.update()` calls. Replaced `_getUserId()` helper with `_currentUserId` getter using `FirebaseAuth.instance.currentUser?.uid`. Rewrote entire file to remove duplicate function bodies that accumulated across response limits.

### lib/features/map/presentation/cubit/map_cubit.dart
**Changed**: Added `part 'map_state.dart'` directive (was missing after import fix). Verified all imports needed by `map_state.dart` (Equatable, AppConfig, RouteResult, PlaceSuggestion) are present in the parent file.

### lib/features/trips/data/repositories/trips_repository_impl.dart
**Changed**: Added `latlong2` import back after it was accidentally removed. Import is needed for `LatLng` usage in the `createRideRequest` method.

## drift_driver

### lib/features/auth/presentation/pages/driver_signin_page.dart
**Changed**: Fixed broken import path for `driver_forgot_pass_page.dart`. Was `'../../../../../../features/auth/presentation/pages/driver_forgot_pass_page.dart'` (too many `../`). Fixed to `'driver_forgot_pass_page.dart'` (same directory).

### lib/features/auth/presentation/cubit/driver_auth_cubit.dart
**Changed**: Added `DriverAuthRepository?` optional parameter and `driverDocExists()` check after sign-in to detect drivers who authenticated via Google/other but have no Firestore document → route to `CompleteProfilePage`.

### lib/core/di/driver_injection.dart
**Changed**: Updated `DriverAuthCubit` registration to pass `repository: dsl<DriverAuthRepository>()` for the new driver-doc-exists check.

### lib/features/home/presentation/widgets/driver_logout_handler.dart
**Changed**: Replaced `dsl<DriverAuthCubit>().signOut()` with `FirebaseAuth.instance.signOut()` directly. Removed unused `driver_injection.dart` and `driver_auth_cubit.dart` imports.

## Both Apps — Global Fix

### All Dart files
**Changed**: Replaced all occurrences of `colors.onBackground` with `colors.onSurface` — `onBackground` is deprecated in Material 3 and causes warnings. Applied via `sed -i` bulk replacement across all files in both apps.
