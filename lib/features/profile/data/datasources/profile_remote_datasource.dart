import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/logging/app_logger.dart';
import '../../../../shared/services/image_upload_service.dart';

abstract class ProfileRemoteDataSource {
  Future<String> updateDisplayName(String newName);
  Future<String> updateProfilePicture();
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final ImageUploadService _imageUploadService;
  final ImagePicker _picker;

  ProfileRemoteDataSourceImpl({
    required FirebaseAuth auth,
    required FirebaseFirestore firestore,
    required ImageUploadService imageUploadService,
  })  : _auth = auth,
        _firestore = firestore,
        _imageUploadService = imageUploadService,
        _picker = ImagePicker();

  @override
  Future<String> updateDisplayName(String newName) async {
    final trimmed = newName.trim();

    if (trimmed.isEmpty) throw const ServerException('Name cannot be empty');
    if (trimmed.length < 2) {
      throw const ServerException('Name must be at least 2 characters');
    }
    if (trimmed.length > 50) {
      throw const ServerException('Name must be less than 50 characters');
    }

    final user = _auth.currentUser;
    if (user == null) throw const ServerException('No user logged in');

    if (user.displayName == trimmed) {
      throw const ServerException('Name is the same');
    }

    await user.updateDisplayName(trimmed);
    await _firestore
        .collection(AppConfig.usersCollection)
        .doc(user.uid)
        .update({
      AppConfig.fieldName: trimmed,
      'displayName': trimmed,
      AppConfig.fieldUpdatedAt: FieldValue.serverTimestamp(),
    });
    await user.reload();

    AppLogger.i('Display name updated', trimmed);
    return trimmed;
  }

  @override
  Future<String> updateProfilePicture() async {
    final user = _auth.currentUser;
    if (user == null) throw const ServerException('No user logged in');

    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 512,
      maxHeight: 512,
      imageQuality: 75,
    );

    if (image == null) throw const ServerException('Cancelled');

    final imageFile = File(image.path);
    final downloadUrl = await _imageUploadService.uploadImage(imageFile);

    await user.updatePhotoURL(downloadUrl);
    await user.reload();

    await _firestore
        .collection(AppConfig.usersCollection)
        .doc(user.uid)
        .update({
      AppConfig.fieldPhotoUrl: downloadUrl,
      AppConfig.fieldPhoto: downloadUrl,
      AppConfig.fieldUpdatedAt: FieldValue.serverTimestamp(),
    });

    AppLogger.i('Profile picture updated');
    return downloadUrl;
  }
}