import 'dart:convert';
import 'dart:io';
import '../../core/config/app_config.dart';
import '../../core/error/exceptions.dart';
import '../../core/logging/app_logger.dart';
import '../../core/network/http_client.dart';

class ImageUploadService {
  final AppHttpClient _httpClient;

  ImageUploadService({required AppHttpClient httpClient})
      : _httpClient = httpClient;

  Future<String> uploadImage(File imageFile) async {
    try {
      AppLogger.d('Uploading image to ImgBB');
      final bytes = await imageFile.readAsBytes();
      final base64Image = base64Encode(bytes);

      final response = await _httpClient.post(
        Uri.parse(
            '${AppConfig.imgbbUploadUrl}?key=${AppConfig.imgbbApiKey}'),
        body: {'image': base64Image},
        timeout: const Duration(seconds: AppConfig.uploadTimeoutSeconds),
      );

      if (response['success'] == true) {
        final url = response['data']['url'] as String;
        AppLogger.i('Image uploaded successfully', url);
        return url;
      }

      throw UploadException(
          'ImgBB upload failed: ${response['error']?['message'] ?? 'unknown'}');
    } on UploadException {
      rethrow;
    } catch (e) {
      AppLogger.e('Image upload error', e);
      throw UploadException(e.toString());
    }
  }
}