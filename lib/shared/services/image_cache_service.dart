// lib/shared/services/image_cache_service.dart

import 'package:flutter/painting.dart';
import '../../core/logging/app_logger.dart';

class ImageCacheService {
  ImageCacheService._();
  static final ImageCacheService instance = ImageCacheService._();

  void initialize() {
    // 150 MB disk cache, 75 MB memory cache
    PaintingBinding.instance.imageCache.maximumSizeBytes = 75 << 20;
    PaintingBinding.instance.imageCache.maximumSize = 200;
    AppLogger.i(
      'ImageCache initialized',
      'memory=${PaintingBinding.instance.imageCache.maximumSizeBytes ~/ (1 << 20)}MB '
      'entries=${PaintingBinding.instance.imageCache.maximumSize}',
    );
  }

  void prewarm(List<String> urls) {
    for (final url in urls) {
      precacheImageUrl(url);
    }
  }

  void precacheImageUrl(String url) {
    if (url.isEmpty) return;
    final provider = NetworkImage(url);
    provider.resolve(ImageConfiguration.empty).addListener(
      ImageStreamListener(
        (_, __) => AppLogger.d('Prewarmed image', url),
        onError: (e, st) => AppLogger.w('Prewarm failed', url),
      ),
    );
  }

  void clearMemoryCache() {
    PaintingBinding.instance.imageCache.clear();
    AppLogger.i('Memory image cache cleared');
  }

  int get currentSizeBytes =>
      PaintingBinding.instance.imageCache.currentSizeBytes;
  int get currentCount =>
      PaintingBinding.instance.imageCache.currentSize;
}
