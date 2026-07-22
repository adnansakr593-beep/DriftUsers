import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift_app/core/config/app_config.dart';
import 'package:drift_app/shared/services/fcm_service.dart';
import 'package:drift_app/shared/widgets/glass_container.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../../auth/presentation/pages/sign_in_page.dart';

Future<void> handleLogout(
  BuildContext context,
  ColorScheme colors,
  bool isLoggingOut,
) async {
  if (isLoggingOut) return;
  isLoggingOut = true;

  final userId = FirebaseAuth.instance.currentUser?.uid;

  if (userId != null) {
    try {
      await FirebaseFirestore.instance
          .collection(AppConfig.usersCollection)
          .doc(userId)
          .update({
        AppConfig.fieldIsOnline: false,
        AppConfig.fieldLastSeen: FieldValue.serverTimestamp(),
      });
    } catch (_) {}
  }

  try {
    await FcmService.instance.deleteToken();
  } catch (_) {}

  if (!context.mounted) {
    isLoggingOut = false;
    return;
  }

  showDialog(
    context: context,
    barrierDismissible: false,
    useRootNavigator: false,
    builder: (_) => Dialog(
      backgroundColor: Colors.transparent,
      child: GlassContainer(
        border: Border.all(
          color: colors.onSurface.withOpacity(0.3),
          width: 1,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: 24,
          vertical: 32,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Logging out...',
              style: TextStyle(
                color: colors.onSurface,
                fontWeight: FontWeight.bold,
                fontSize: 18,
                fontFamily: AppConfig.fontFamily,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 48,
              width: 48,
              child: CircularProgressIndicator(
                color: colors.onSurface,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  await WidgetsBinding.instance.endOfFrame;

  try {
    await FirebaseAuth.instance.signOut();

    if (!context.mounted) {
      isLoggingOut = false;
      return;
    }

    Navigator.of(context).pop();

    Navigator.pushNamedAndRemoveUntil(
      context,
      SignInPage.id,
      (route) => false,
    );
  } catch (e) {
    if (context.mounted) {
      Navigator.of(context).pop();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Logout failed: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  } finally {
    isLoggingOut = false;
  }
}
