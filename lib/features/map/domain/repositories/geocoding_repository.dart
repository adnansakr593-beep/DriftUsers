import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/place_suggestion.dart';

abstract class GeocodingRepository {
  Future<Either<Failure, List<PlaceSuggestion>>> searchPlaces(String query);
  Future<Either<Failure, String>> reverseGeocode(double lat, double lng);
}