import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';

abstract class ProfileRepository {
  Future<Either<Failure, String>> updateDisplayName(String newName);
  Future<Either<Failure, String>> updateProfilePicture();
}