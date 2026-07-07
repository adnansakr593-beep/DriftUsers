import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/logging/app_logger.dart';
import '../../domain/entities/saved_location.dart';
import '../../domain/repositories/saved_locations_repository.dart';
import '../datasources/saved_locations_datasource.dart';
import '../models/saved_location_model.dart';

class SavedLocationsRepositoryImpl implements SavedLocationsRepository {
  final SavedLocationsDataSource _dataSource;

  SavedLocationsRepositoryImpl({required SavedLocationsDataSource dataSource})
      : _dataSource = dataSource;

  @override
  Stream<Either<Failure, List<SavedLocation>>> watchLocations(
      String userId) {
    return _dataSource.watchLocations(userId).map<Either<Failure, List<SavedLocation>>>(
      (locations) => Right(locations),
    ).handleError((e) {
      AppLogger.e('watchLocations stream error', e);
      return Left(ServerFailure(e.toString()));
    });
  }

  @override
  Future<Either<Failure, void>> addLocation(
      String userId, SavedLocation location) async {
    try {
      await _dataSource.addLocation(
          userId, SavedLocationModel.fromDomain(location));
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateLocation(
      String userId, SavedLocation location) async {
    try {
      await _dataSource.updateLocation(
          userId, SavedLocationModel.fromDomain(location));
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteLocation(
      String userId, String id) async {
    try {
      await _dataSource.deleteLocation(userId, id);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }
}