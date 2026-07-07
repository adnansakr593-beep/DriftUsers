# Drift — Project Overview

## Purpose
Drift is an Egyptian ride-hailing platform with reverse pricing (rider sets price, driver accepts/declines).

## Folder Structure
```
drift_app/     ← Flutter rider app (Firebase project: drift-11)
drift_driver/  ← Flutter driver app (same Firebase project)
```

## Clean Architecture
Each app uses 3 layers per feature:
- **Domain**: entities, repository contracts, use cases (pure Dart)
- **Data**: Firestore/HTTP datasources, models, repository impls
- **Presentation**: Flutter pages, widgets, Cubits

## Feature Organization
```
lib/features/{feature}/
  data/datasources/
  data/models/
  data/repositories/
  domain/entities/
  domain/repositories/
  domain/usecases/
  presentation/cubit/
  presentation/pages/
  presentation/widgets/
```

## Dependency Injection
- Library: `get_it`
- User app: `lib/core/di/injection.dart` → `initDependencies()`
- Driver app: `lib/core/di/driver_injection.dart` → `initDriverDependencies()`
- Cubits: `registerFactory` (new instance per call)
- Repos/Services: `registerLazySingleton`

## Firebase Services Used
- Firebase Auth (email/password + Google)
- Cloud Firestore (all data)
- FCM (service exists, not initialized in main.dart yet)
- Remote Config (service exists, not initialized yet)
- Crashlytics (service exists, not initialized yet)

## State Management
- `flutter_bloc` Cubit pattern
- All cubits extend `SafeCubit<S>` which extends `Cubit<S> with StreamManager`
- States extend `Equatable`
- `StreamManager` auto-cancels subscriptions on close

## Navigation
### User App
- Route strings as static `id` on each page class
- `AuthWrapper` in main.dart watches Firebase auth stream
- Routes: sign_in, sign_up, forgot_password, map_page, history_page

### Driver App
- Same pattern
- Routes: driver_signin, driver_register, complete_profile, driver_forgot_pass, driver_home, earnings_page

## Firestore Collections
```
users/{uid}/saved_locations/{docId}
drivers/{uid}
ride_requests/{id}
trips/{id}
```

## Authentication Flow
### Rider
1. `AuthWrapper` listens to `FirebaseAuth.authStateChanges()`
2. Signed in → `MapPage`
3. Signed out → `SignInPage`
4. Sign in/up via `AuthCubit` → `AuthRemoteDataSource` → Firebase Auth + Firestore

### Driver
1. `_DriverAuthWrapper` listens to `FirebaseAuth.authStateChanges()`
2. Signed in → `DriverHomePage`
3. No Firestore doc → `CompleteProfilePage`
4. Sign in via `DriverAuthCubit` → `DriverAuthDataSource`

## Rider Flow
1. GPS acquired via `LocationService.getCurrentLocation()`
2. Search destination via Nominatim (Nominatim API → `GeocodingDataSource`)
3. Route calculated via OSRM (`RoutingDataSource`)
4. Trip mode + price set in `TripBottomSheet`
5. "Start Trip" → creates `ride_requests` document (needs Firestore connection — currently timer simulation)

## Driver Flow
1. Toggle online → `DriverStatusCubit.goOnline()` → sets Firestore + starts GPS stream
2. `RideRequestsCubit` listens to pending requests, filters by 15km radius
3. Accept → `DriverFirestoreDataSource.acceptRequest()` Firestore transaction → creates `trips` doc
4. `ActiveTripCubit` streams `trips/{id}`, broadcasts GPS to `trips/{id}.driverLocation`
5. Status progression: driverEnRoute → arrived → inProgress → completed

## Trip Lifecycle
Firestore `trips.status` values:
- `driverEnRoute` → driver heading to pickup
- `arrived` → driver at pickup
- `inProgress` → rider in car
- `completed` / `cancelled`
