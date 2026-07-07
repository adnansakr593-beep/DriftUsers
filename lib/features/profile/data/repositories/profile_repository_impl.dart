import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/logging/app_logger.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_remote_datasource.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileRemoteDataSource _dataSource;

  ProfileRepositoryImpl({required ProfileRemoteDataSource dataSource})
      : _dataSource = dataSource;

  @override
  Future<Either<Failure, String>> updateDisplayName(String newName) async {
    try {
      final result = await _dataSource.updateDisplayName(newName);
      return Right(result);
    } on ServerException catch (e) {
      AppLogger.w('updateDisplayName failed', e.message);
      return Left(ServerFailure(e.message));
    } catch (e) {
      AppLogger.e('updateDisplayName unknown error', e);
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> updateProfilePicture() async {
    try {
      final result = await _dataSource.updateProfilePicture();
      return Right(result);
    } on ServerException catch (e) {
      if (e.message == 'Cancelled') return const Right('');
      AppLogger.w('updateProfilePicture failed', e.message);
      return Left(ServerFailure(e.message));
    } on UploadException catch (e) {
      AppLogger.e('updateProfilePicture upload error', e.message);
      return Left(UploadFailure(e.message));
    } catch (e) {
      AppLogger.e('updateProfilePicture unknown error', e);
      return Left(UnknownFailure(e.toString()));
    }
  }
}
