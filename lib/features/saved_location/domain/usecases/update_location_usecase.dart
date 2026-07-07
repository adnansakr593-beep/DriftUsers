import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/saved_location.dart';
import '../repositories/saved_locations_repository.dart';

class UpdateLocationUseCase {
  final SavedLocationsRepository _repository;
  UpdateLocationUseCase(this._repository);

  Future<Either<Failure, void>> call(String userId, SavedLocation location) =>
      _repository.updateLocation(userId, location);
}