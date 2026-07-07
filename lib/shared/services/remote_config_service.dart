// lib/shared/services/remote_config_service.dart

import 'package:firebase_remote_config/firebase_remote_config.dart';
import '../../core/logging/app_logger.dart';

class RemoteConfigService {
  RemoteConfigService._();
  static final RemoteConfigService instance = RemoteConfigService._();

  final FirebaseRemoteConfig _config = FirebaseRemoteConfig.instance;

  // Config keys
  static const _keyMinAppVersion = 'min_app_version';
  static const _keyForceUpdate = 'force_update';
  static const _keyMaintenanceMode = 'maintenance_mode';
  static const _keyMaintenanceMessage = 'maintenance_message';
  static const _keyMaxPassengerRadius = 'max_passenger_radius_km';
  static const _keyMaxDriverRadius = 'max_driver_radius_km';
  static const _keyBasePriceRide = 'base_price_ride_per_km';
  static const _keyBasePriceCityToCity = 'base_price_city_per_km';
  static const _keyBasePriceDelivery = 'base_price_delivery_per_km';
  static const _keyBasePriceTakeMeOut = 'base_price_takemeout_per_km';
  static const _keySurgeMultiplier = 'surge_price_multiplier';
  static const _keyRideRequestTimeoutMinutes = 'ride_request_timeout_minutes';
  static const _keyEnableGeohashSearch = 'enable_geohash_search';

  Future<void> initialize() async {
    await _config.setConfigSettings(RemoteConfigSettings(
      fetchTimeout: const Duration(seconds: 10),
      minimumFetchInterval: const Duration(hours: 1),
    ));

    await _config.setDefaults({
      _keyMinAppVersion: '1.0.0',
      _keyForceUpdate: false,
      _keyMaintenanceMode: false,
      _keyMaintenanceMessage: 'We are down for maintenance. Please try again soon.',
      _keyMaxPassengerRadius: 50.0,
      _keyMaxDriverRadius: 15.0,
      _keyBasePriceRide: 3.5,
      _keyBasePriceCityToCity: 5.0,
      _keyBasePriceDelivery: 4.0,
      _keyBasePriceTakeMeOut: 6.0,
      _keySurgeMultiplier: 1.0,
      _keyRideRequestTimeoutMinutes: 10,
      _keyEnableGeohashSearch: true,
    });

    try {
      await _config.fetchAndActivate();
      AppLogger.i('Remote Config fetched successfully');
    } catch (e) {
      AppLogger.w('Remote Config fetch failed, using defaults', e);
    }
  }

  // Typed accessors
  String get minAppVersion => _config.getString(_keyMinAppVersion);
  bool get forceUpdate => _config.getBool(_keyForceUpdate);
  bool get maintenanceMode => _config.getBool(_keyMaintenanceMode);
  String get maintenanceMessage => _config.getString(_keyMaintenanceMessage);
  double get maxPassengerRadiusKm => _config.getDouble(_keyMaxPassengerRadius);
  double get maxDriverRadiusKm => _config.getDouble(_keyMaxDriverRadius);
  double get basePriceRide => _config.getDouble(_keyBasePriceRide);
  double get basePriceCityToCity => _config.getDouble(_keyBasePriceCityToCity);
  double get basePriceDelivery => _config.getDouble(_keyBasePriceDelivery);
  double get basePriceTakeMeOut => _config.getDouble(_keyBasePriceTakeMeOut);
  double get surgeMultiplier => _config.getDouble(_keySurgeMultiplier);
  int get rideRequestTimeoutMinutes =>
      _config.getInt(_keyRideRequestTimeoutMinutes);
  bool get enableGeohashSearch => _config.getBool(_keyEnableGeohashSearch);

  double pricePerKm(String tripMode) {
    switch (tripMode) {
      case 'ride':
        return basePriceRide * surgeMultiplier;
      case 'cityToCity':
        return basePriceCityToCity * surgeMultiplier;
      case 'delivery':
        return basePriceDelivery * surgeMultiplier;
      case 'takeMeOut':
        return basePriceTakeMeOut * surgeMultiplier;
      default:
        return basePriceRide * surgeMultiplier;
    }
  }
}
