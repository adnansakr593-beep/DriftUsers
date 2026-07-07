import 'package:dartz/dartz.dart';
import 'package:drift_app/core/error/failures.dart';
import 'package:drift_app/features/profile/domain/repositories/profile_repository.dart';

class UpdateDisplayNameUseCase {
  final ProfileRepository _repository;
  UpdateDisplayNameUseCase(this._repository);

  Future<Either<Failure, String>> call(String newName) =>
      _repository.updateDisplayName(newName);
}