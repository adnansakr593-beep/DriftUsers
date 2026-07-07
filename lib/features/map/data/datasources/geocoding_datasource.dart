import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/config/app_config.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/logging/app_logger.dart';
import '../../domain/entities/place_suggestion.dart';

abstract class GeocodingDataSource {
  Future<List<PlaceSuggestion>> searchPlaces(String query);
  Future<String> reverseGeocode(double lat, double lng);
}

class GeocodingDataSourceImpl implements GeocodingDataSource {
  final http.Client _client;
  final Map<String, List<PlaceSuggestion>> _cache = {};
  static const int _maxCacheSize = 50;

  GeocodingDataSourceImpl({http.Client? client})
      : _client = client ?? http.Client();

  @override
  Future<List<PlaceSuggestion>> searchPlaces(String query) async {
    final trimmed = query.trim();
    if (trimmed.length < 2) return [];

    if (_cache.containsKey(trimmed)) {
      AppLogger.d('Geocoding cache hit', trimmed);
      return _cache[trimmed]!;
    }

    try {
      final url = Uri.parse(
        '${AppConfig.nominatimBaseUrl}/search'
        '?q=${Uri.encodeComponent(trimmed)}'
        '&format=json&limit=5&addressdetails=1',
      );
      final response = await _client.get(url, headers: {
        'User-Agent': AppConfig.nominatimUserAgent,
      }).timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        throw NetworkException('Nominatim HTTP ${response.statusCode}');
      }

      final data = jsonDecode(response.body) as List;
      final suggestions = data.map((e) {
        final addr = e['address'] as Map<String, dynamic>? ?? {};
        final shortName = (addr['city'] ??
                addr['town'] ??
                addr['village'] ??
                addr['county'] ??
                (e['display_name'] as String?)?.split(',').first ??
                '') as String;
        return PlaceSuggestion(
          displayName: e['display_name'] as String? ?? '',
          shortName: shortName,
          lat: double.tryParse(e['lat'].toString()) ?? 0.0,
          lng: double.tryParse(e['lon'].toString()) ?? 0.0,
        );
      }).toList();

      if (_cache.length >= _maxCacheSize) {
        _cache.remove(_cache.keys.first);
      }
      _cache[trimmed] = suggestions;

      AppLogger.d('Geocoding results', suggestions.length);
      return suggestions;
    } catch (e) {
      AppLogger.e('Geocoding error', e);
      throw NetworkException(e.toString());
    }
  }

  @override
  Future<String> reverseGeocode(double lat, double lng) async {
    try {
      final url = Uri.parse(
        '${AppConfig.nominatimBaseUrl}/reverse'
        '?lat=$lat&lon=$lng&format=json',
      );
      final response = await _client.get(url, headers: {
        'User-Agent': AppConfig.nominatimUserAgent,
      }).timeout(const Duration(seconds: 8));

      if (response.statusCode != 200) return '';

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return data['display_name'] as String? ?? '';
    } catch (e) {
      AppLogger.e('ReverseGeocode error', e);
      return '';
    }
  }
}