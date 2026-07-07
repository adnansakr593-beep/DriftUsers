import 'package:dartz/dartz.dart';
import 'package:drift_app/features/saved_location/domain/entities/saved_location.dart';
import '../../../../core/error/failures.dart';
import '../repositories/saved_locations_repository.dart';

class WatchLocationsUseCase {
  final SavedLocationsRepository _repository;
  WatchLocationsUseCase(this._repository);

  Stream<Either<Failure, List<SavedLocation>>> call(String userId) =>
      _repository.watchLocations(userId);
}