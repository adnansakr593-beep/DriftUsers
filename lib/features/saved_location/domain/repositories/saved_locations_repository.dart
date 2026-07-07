import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/saved_location.dart';

abstract class SavedLocationsRepository {
  Stream<Either<Failure, List<SavedLocation>>> watchLocations(String userId);
  Future<Either<Failure, void>> addLocation(String userId, SavedLocation location);
  Future<Either<Failure, void>> updateLocation(String userId, SavedLocation location);
  Future<Either<Failure, void>> deleteLocation(String userId, String id);
}