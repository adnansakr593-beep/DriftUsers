import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/logging/app_logger.dart';
import '../../domain/entities/route_result.dart';

abstract class RoutingDataSource {
  Future<RouteResult> getRoute({
    required LatLng origin,
    required LatLng destination,
  });
}

class RoutingDataSourceImpl implements RoutingDataSource {
  final http.Client _client;

  RoutingDataSourceImpl({http.Client? client})
      : _client = client ?? http.Client();

  @override
  Future<RouteResult> getRoute({
    required LatLng origin,
    required LatLng destination,
  }) async {
    try {
      return await _osrmRoute(origin, destination);
    } catch (e) {
      AppLogger.w('OSRM failed, using straight-line fallback', e);
      return _straightLineRoute(origin, destination);
    }
  }

  Future<RouteResult> _osrmRoute(LatLng origin, LatLng dest) async {
    final url = Uri.parse(
      '${AppConfig.osrmBaseUrl}/'
      '${origin.longitude},${origin.latitude};'
      '${dest.longitude},${dest.latitude}'
      '?overview=full&geometries=polyline',
    );

    final response = await _client.get(url, headers: {
      'User-Agent': AppConfig.nominatimUserAgent,
    }).timeout(const Duration(seconds: AppConfig.routeTimeoutSeconds));

    if (response.statusCode != 200) {
      throw NetworkException('OSRM HTTP ${response.statusCode}');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    if (json['code'] != 'Ok') {
      throw NetworkException('OSRM error: ${json['code']}');
    }

    final route = json['routes'][0] as Map<String, dynamic>;
    final distanceM = (route['distance'] as num).toDouble();
    final durationS = (route['duration'] as num).toDouble();
    final points = PolylineDecoder.decode(route['geometry'] as String);

    AppLogger.d('Route calculated', '${(distanceM / 1000).toStringAsFixed(1)}km');

    return RouteResult(
      points: points,
      distanceKm: distanceM / 1000,
      durationMin: durationS / 60,
    );
  }

  RouteResult _straightLineRoute(LatLng origin, LatLng dest) {
    const calc = Distance();
    final meters = calc.as(LengthUnit.Meter, origin, dest);
    return RouteResult(
      points: [origin, dest],
      distanceKm: meters / 1000,
      durationMin: (meters / 1000) / 0.5,
    );
  }
}