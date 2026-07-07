import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/logging/app_logger.dart';
import '../models/saved_location_model.dart';

abstract class SavedLocationsDataSource {
  Stream<List<SavedLocationModel>> watchLocations(String userId);
  Future<void> addLocation(String userId, SavedLocationModel location);
  Future<void> updateLocation(String userId, SavedLocationModel location);
  Future<void> deleteLocation(String userId, String id);
}

class SavedLocationsDataSourceImpl implements SavedLocationsDataSource {
  final FirebaseFirestore _firestore;

  SavedLocationsDataSourceImpl({required FirebaseFirestore firestore})
      : _firestore = firestore;

  CollectionReference<Map<String, dynamic>> _col(String userId) =>
      _firestore
          .collection(AppConfig.usersCollection)
          .doc(userId)
          .collection(AppConfig.savedLocationsCollection);

  @override
  Stream<List<SavedLocationModel>> watchLocations(String userId) {
    return _col(userId).snapshots().map((snap) => snap.docs
        .map((d) => SavedLocationModel.fromFirestore(d.id, d.data()))
        .toList());
  }

  @override
  Future<void> addLocation(String userId, SavedLocationModel location) async {
    try {
      await _col(userId).add(location.toFirestore());
      AppLogger.d('SavedLocation added for $userId');
    } catch (e) {
      AppLogger.e('addLocation error', e);
      throw ServerException(e.toString());
    }
  }

  @override
  Future<void> updateLocation(
      String userId, SavedLocationModel location) async {
    try {
      await _col(userId).doc(location.id).update(location.toFirestore());
    } catch (e) {
      AppLogger.e('updateLocation error', e);
      throw ServerException(e.toString());
    }
  }

  @override
  Future<void> deleteLocation(String userId, String id) async {
    try {
      await _col(userId).doc(id).delete();
    } catch (e) {
      AppLogger.e('deleteLocation error', e);
      throw ServerException(e.toString());
    }
  }
}
