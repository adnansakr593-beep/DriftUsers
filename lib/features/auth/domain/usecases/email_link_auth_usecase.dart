import 'package:dartz/dartz.dart';
import 'package:drift_app/core/error/failures.dart';
import 'package:drift_app/features/auth/domain/repositories/auth_repository.dart';

class EmailLinkAuthUsecase {
  final AuthRepository _repository;
  EmailLinkAuthUsecase(this._repository);

  Future<Either<Failure, void>> call() =>
      _repository.emailLinkAuth();
}
