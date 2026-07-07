import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/logging/app_logger.dart';
import '../../domain/entities/place_suggestion.dart';
import '../../domain/repositories/geocoding_repository.dart';
import '../datasources/geocoding_datasource.dart';

class GeocodingRepositoryImpl implements GeocodingRepository {
  final GeocodingDataSource _dataSource;
  GeocodingRepositoryImpl({required GeocodingDataSource dataSource})
      : _dataSource = dataSource;

  @override
  Future<Either<Failure, List<PlaceSuggestion>>> searchPlaces(
      String query) async {
    try {
      final results = await _dataSource.searchPlaces(query);
      return Right(results);
    } on NetworkException catch (e) {
      AppLogger.w('searchPlaces network error', e.message);
      return Left(NetworkFailure(e.message));
    } catch (e) {
      AppLogger.e('searchPlaces unknown error', e);
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> reverseGeocode(double lat, double lng) async {
    try {
      final result = await _dataSource.reverseGeocode(lat, lng);
      return Right(result);
    } on NetworkException catch (e) {
      return Left(NetworkFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }
}