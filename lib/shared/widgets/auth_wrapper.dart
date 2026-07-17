import 'package:drift_app/core/di/injection.dart';
import 'package:drift_app/features/auth/presentation/pages/email_verification_page.dart';
import 'package:drift_app/features/auth/presentation/pages/sign_in_page.dart';
import 'package:drift_app/features/map/presentation/pages/map_page.dart';
import 'package:drift_app/shared/services/fcm_service.dart';
import 'package:drift_app/shared/services/presence_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> with WidgetsBindingObserver {
  late final PresenceService _presence;
  bool _fcmInitialized = false;
  bool _checkingVerification = false;
  bool? _emailVerified;
  String? _checkedForUid;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _presence = sl<PresenceService>();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    if (state == AppLifecycleState.resumed) {
      _presence.setOnline();
      _refreshVerification(user);
    } else if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      _presence.setOffline();
    }
  }

  void _initFcmIfNeeded() {
    if (_fcmInitialized) return;
    _fcmInitialized = true;
    FcmService.instance.initialize(
      onMessageTap: (RemoteMessage message) {
        final type = message.data['type'];
        if (type == null) return;
        Navigator.of(context).pushNamedAndRemoveUntil(
          MapPage.id,
          (route) => false,
        );
      },
    );
  }

  Future<void> _refreshVerification(User user) async {
    if (_checkingVerification) return;
    if (_checkedForUid == user.uid && _emailVerified == true) return;
    _checkingVerification = true;
    try {
      await user.reload();
      final refreshed = FirebaseAuth.instance.currentUser;
      if (!mounted) return;
      setState(() {
        _emailVerified = refreshed?.emailVerified ?? false;
        _checkedForUid = user.uid;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _emailVerified = user.emailVerified;
        _checkedForUid = user.uid;
      });
    } finally {
      _checkingVerification = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          final colors = Theme.of(context).colorScheme;
          return Scaffold(
            backgroundColor: colors.background,
            body: Center(
              child: CircularProgressIndicator(color: colors.primary),
            ),
          );
        }

        final user = snapshot.data;

        if (user == null) {
          _fcmInitialized = false;
          _emailVerified = null;
          _checkedForUid = null;
          return const SignInPage();
        }

        if (_checkedForUid != user.uid) {
          _refreshVerification(user);
          final colors = Theme.of(context).colorScheme;
          return Scaffold(
            backgroundColor: colors.background,
            body: Center(
              child: CircularProgressIndicator(color: colors.primary),
            ),
          );
        }

        if (_emailVerified == false) {
          return const EmailVerificationPage();
        }

        WidgetsBinding.instance.addPostFrameCallback((_) {
          _presence.setOnline();
          _initFcmIfNeeded();
        });
        return const MapPage();
      },
    );
  }
}