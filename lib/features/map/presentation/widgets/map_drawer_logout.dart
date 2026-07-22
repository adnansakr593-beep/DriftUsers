// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import '../../../../core/config/app_config.dart';
// import '../../../../features/auth/presentation/pages/sign_in_page.dart';
// import '../../../../shared/services/fcm_service.dart';
// import '../../../../shared/widgets/app_button.dart';
// import '../../../../shared/widgets/glass_container.dart';

// void confirmMapDrawerLogOut(BuildContext context, ColorScheme colors) {
//   // Confirmation dialog entry point. This must always be reached from a
//   // "Log Out" tap — logout itself only ever runs from inside
//   // `_handleLogout`, which is only wired to the "Logout" button below.
//   // Tapping the drawer item must never call `_handleLogout` directly.
//   showDialog(
//     context: context,
//     barrierDismissible: false,
//     // Attach to the nearest Navigator so the confirmation dialog reliably
//     // inherits the app's current theme, matching the rest of the design
//     // system's dialogs (see rating dialog fix).
//     useRootNavigator: false,
//     builder: (_) => Padding(
//       padding: const EdgeInsets.symmetric(vertical: 260, horizontal: 15),
//       child: GlassContainer(
//         border: Border.all(color: colors.onSurface.withOpacity(0.3), width: 1),
//         padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 40),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//           children: [
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 25.0),
//               child: Text(
//                 'Do you sure you want to logout?',
//                 style: TextStyle(
//                   color: colors.onSurface,
//                   fontWeight: FontWeight.bold,
//                   fontSize: 18,
//                   fontFamily: AppConfig.fontFamily,
//                 ),
//               ),
//             ),
//             const SizedBox(height: 5),
//             Row(
//               children: [
//                 Expanded(
//                   child: AppButton(
//                     text: 'Cancel',
//                     onTap: () => Navigator.pop(context),
//                   ),
//                 ),
//                 const SizedBox(width: 5),
//                 Expanded(
//                   child: AppButton(
//                     text: _isLoggingOut ? 'Logging out...' : 'Logout',
//                     icon: _isLoggingOut
//                         ? null
//                         : const Icon(
//                             Icons.logout_rounded,
//                             color: Colors.redAccent,
//                           ),
//                     onTap: _isLoggingOut
//                         ? null
//                         : () async {
//                             //Navigator.of(context).pop();
//                             await _handleLogout(context, colors);
//                           },
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     ),
//   );
// }

// bool _isLoggingOut = false;

// Future<void> _handleLogout(BuildContext context, ColorScheme colors) async {
//   if (_isLoggingOut) return;
//   _isLoggingOut = true;

//   final userId = FirebaseAuth.instance.currentUser?.uid;
//   if (userId != null) {
//     try {
//       await FirebaseFirestore.instance
//           .collection(AppConfig.usersCollection)
//           .doc(userId)
//           .update({
//         AppConfig.fieldIsOnline: false,
//         AppConfig.fieldLastSeen: FieldValue.serverTimestamp(),
//       });
//     } catch (_) {}
//   }

//   try {
//     await FcmService.instance.deleteToken();
//   } catch (_) {}

//   if (!context.mounted) {
//     _isLoggingOut = false;
//     return;
//   }

//   showDialog(
//     context: context,
//     barrierDismissible: false,
//     useRootNavigator: false,
//     builder: (_) => GlassContainer(
//       border: Border.all(color: colors.onSurface.withOpacity(0.3), width: 1),
//       padding: const EdgeInsets.symmetric(horizontal: 45, vertical: 280),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//         children: [
//           Text(
//             'Logging out...',
//             style: TextStyle(
//               color: colors.onSurface,
//               fontWeight: FontWeight.bold,
//               fontSize: 18,
//               fontFamily: AppConfig.fontFamily,
//             ),
//           ),
//           SizedBox(
//             height: 65,
//             child: Center(
//               child: CircularProgressIndicator(color: colors.onSurface),
//             ),
//           ),
//         ],
//       ),
//     ),
//   );

//   try {
//     await FirebaseAuth.instance.signOut();

//     if (!context.mounted) {
//       _isLoggingOut = false;
//       return;
//     }

//     Navigator.pop(context);

//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(
//           'Logged out successfully',
//           style: TextStyle(
//               color: colors.onSurface, fontFamily: AppConfig.fontFamily),
//         ),
//         backgroundColor: colors.background,
//         behavior: SnackBarBehavior.floating,
//         duration: const Duration(seconds: 2),
//       ),
//     );

//     Navigator.pushNamedAndRemoveUntil(
//       context,
//       SignInPage.id,
//       (route) => false,
//     );
//   } catch (e) {
//     if (context.mounted) {
//       Navigator.pop(context);
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Logout failed: $e'),
//           backgroundColor: Colors.red,
//           behavior: SnackBarBehavior.floating,
//         ),
//       );
//     }
//   } finally {
//     _isLoggingOut = false;
//   }
// }

import 'package:drift_app/features/map/presentation/widgets/handle_logout.dart';
import 'package:flutter/material.dart';
import '../../../../core/config/app_config.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/glass_container.dart';

bool isLoggingOut = false;

Future<void> confirmMapDrawerLogOut(
  BuildContext context,
  ColorScheme colors,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    useRootNavigator: false,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      child: GlassContainer(
        border: Border.all(
          color: colors.onSurface.withOpacity(0.3),
          width: 1,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: 24,
          vertical: 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Do you want to logout?',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colors.onSurface,
                fontWeight: FontWeight.bold,
                fontSize: 18,
                fontFamily: AppConfig.fontFamily,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    text: 'Cancel',
                    onTap: () => Navigator.pop(ctx, false),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AppButton(
                    text: 'Logout',
                    icon: const Icon(
                      Icons.logout_rounded,
                      color: Colors.redAccent,
                    ),
                    onTap: () => Navigator.pop(ctx, true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );

if (confirmed == true && context.mounted) {
  await handleLogout(
    context,
    colors,
    isLoggingOut,
  );
}
}
