import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/config/app_config.dart';
import '../../core/logging/app_logger.dart';

class PresenceService {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  PresenceService({
    required FirebaseFirestore firestore,
    required FirebaseAuth auth,
  })  : _firestore = firestore,
        _auth = auth;

  String? get _uid => _auth.currentUser?.uid;

  Future<void> setOnline() async {
    final uid = _uid;
    if (uid == null) return;
    try {
      await _firestore
          .collection(AppConfig.usersCollection)
          .doc(uid)
          .update({
        AppConfig.fieldIsOnline: true,
        AppConfig.fieldLastSeen: FieldValue.serverTimestamp(),
      });
      AppLogger.d('Presence: online');
    } catch (e) {
      AppLogger.w('setOnline failed', e);
    }
  }

  Future<void> setOffline() async {
    final uid = _uid;
    if (uid == null) return;
    try {
      await _firestore
          .collection(AppConfig.usersCollection)
          .doc(uid)
          .update({
        AppConfig.fieldIsOnline: false,
        AppConfig.fieldLastSeen: FieldValue.serverTimestamp(),
      });
      AppLogger.d('Presence: offline');
    } catch (e) {
      AppLogger.w('setOffline failed', e);
    }
  }
}