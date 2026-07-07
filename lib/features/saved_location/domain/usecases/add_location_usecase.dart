import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/saved_location.dart';
import '../repositories/saved_locations_repository.dart';

class AddLocationUseCase {
  final SavedLocationsRepository _repository;
  AddLocationUseCase(this._repository);

  Future<Either<Failure, void>> call(String userId, SavedLocation location) =>
      _repository.addLocation(userId, location);
}