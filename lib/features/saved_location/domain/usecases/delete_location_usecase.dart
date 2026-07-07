import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../repositories/saved_locations_repository.dart';

class DeleteLocationUseCase {
  final SavedLocationsRepository _repository;
  DeleteLocationUseCase(this._repository);

  Future<Either<Failure, void>> call(String userId, String id) =>
      _repository.deleteLocation(userId, id);
}