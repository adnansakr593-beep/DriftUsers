import 'package:dartz/dartz.dart';
import 'package:drift_app/core/error/failures.dart';
import 'package:drift_app/features/profile/domain/repositories/profile_repository.dart';


class UpdateProfilePictureUseCase {
  final ProfileRepository _repository;
  UpdateProfilePictureUseCase(this._repository);

  Future<Either<Failure, String>> call() =>
      _repository.updateProfilePicture();
}