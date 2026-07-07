// lib/shared/services/fcm_service.dart

import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../../core/logging/app_logger.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  AppLogger.i('Background FCM message', message.messageId);
}

class FcmService {
  FcmService._();
  static final FcmService instance = FcmService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _tripsChannel =
      AndroidNotificationChannel(
    'drift_trips',
    'Trip Notifications',
    description: 'Real-time trip updates',
    importance: Importance.max,
    playSound: true,
    enableVibration: true,
  );

  static const AndroidNotificationChannel _generalChannel =
      AndroidNotificationChannel(
    'drift_general',
    'General Notifications',
    description: 'General app notifications',
    importance: Importance.defaultImportance,
  );

  Future<void> initialize({
    required Function(RemoteMessage) onMessageTap,
  }) async {
    // Background handler must be registered before app runs
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Request permissions
    await _requestPermissions();

    // Setup local notifications
    await _setupLocalNotifications();

    // Create Android channels
    await _createNotificationChannels();

    // Foreground message handler
    FirebaseMessaging.onMessage.listen((message) {
      AppLogger.d('Foreground FCM message', message.messageId);
      _showLocalNotification(message);
    });

    // App opened from notification (background → foreground)
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      AppLogger.d('Notification tap (background)', message.messageId);
      onMessageTap(message);
    });

    // App opened from terminated state
    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      AppLogger.d('Notification tap (terminated)', initialMessage.messageId);
      onMessageTap(initialMessage);
    }

    // Save token
    await _saveToken();

    // Token refresh listener
    _messaging.onTokenRefresh.listen(_saveTokenString);
  }

  Future<void> _requestPermissions() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
    AppLogger.i('FCM permission status', settings.authorizationStatus.name);
  }

  Future<void> _setupLocalNotifications() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    await _localNotifications.initialize(
      settings: const InitializationSettings(
        android: android,
        iOS: ios,
      ),
    );
  }

  Future<void> _createNotificationChannels() async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      final plugin = _localNotifications.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await plugin?.createNotificationChannel(_tripsChannel);
      await plugin?.createNotificationChannel(_generalChannel);
    }
  }

  Future<void> _showLocalNotification(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;

    final isTrip = message.data['type']?.startsWith('trip') == true ||
        message.data['type']?.startsWith('driver') == true;

    await _localNotifications.show(
      id: notification.hashCode,
      title: notification.title,
      body: notification.body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          isTrip ? 'drift_trips' : 'drift_general',
          isTrip ? 'Trip Notifications' : 'General Notifications',
          importance: Importance.max,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          playSound: true,
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: jsonEncode(message.data),
    );
  }

  Future<void> _saveToken() async {
    final token = await _messaging.getToken();
    if (token != null) {
      await _saveTokenString(token);
    }
  }

  Future<void> _saveTokenString(String token) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    try {
      await FirebaseFirestore.instance.collection('fcm_tokens').doc(uid).set({
        'token': token,
        'platform':
            defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android',
        'updatedAt': FieldValue.serverTimestamp(),
      });
      AppLogger.d('FCM token saved for user', uid);
    } catch (e) {
      AppLogger.e('Failed to save FCM token', e);
    }
  }

  Future<void> deleteToken() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    try {
      await _messaging.deleteToken();
      await FirebaseFirestore.instance
          .collection('fcm_tokens')
          .doc(uid)
          .delete();
      AppLogger.d('FCM token deleted');
    } catch (e) {
      AppLogger.e('Failed to delete FCM token', e);
    }
  }
}
