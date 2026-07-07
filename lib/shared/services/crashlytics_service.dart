// lib/shared/services/crashlytics_service.dart

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import '../../core/logging/app_logger.dart';

class CrashlyticsService {
  CrashlyticsService._();
  static final CrashlyticsService instance = CrashlyticsService._();

  final FirebaseCrashlytics _crashlytics = FirebaseCrashlytics.instance;

  Future<void> initialize() async {
    // Disable in debug mode
    await _crashlytics.setCrashlyticsCollectionEnabled(!kDebugMode);

    // Pass Flutter errors to Crashlytics
    FlutterError.onError = _crashlytics.recordFlutterFatalError;

    // Pass async errors
    PlatformDispatcher.instance.onError = (error, stack) {
      _crashlytics.recordError(error, stack, fatal: true);
      return true;
    };

    AppLogger.i('Crashlytics initialized (enabled: ${!kDebugMode})');
  }

  Future<void> setUser(String userId, {String? email, String? name}) async {
    await _crashlytics.setUserIdentifier(userId);
    if (email != null) {
      await _crashlytics.setCustomKey('email', email);
    }
    if (name != null) {
      await _crashlytics.setCustomKey('name', name);
    }
  }

  Future<void> clearUser() async {
    await _crashlytics.setUserIdentifier('');
  }

  Future<void> recordError(
    dynamic exception,
    StackTrace? stackTrace, {
    String? reason,
    bool fatal = false,
  }) async {
    AppLogger.e('Crashlytics error recorded', exception, stackTrace);
    await _crashlytics.recordError(
      exception,
      stackTrace,
      reason: reason,
      fatal: fatal,
    );
  }

  void log(String message) {
    _crashlytics.log(message);
    AppLogger.d(message);
  }
}
