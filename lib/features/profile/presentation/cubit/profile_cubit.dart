import 'package:equatable/equatable.dart';

import '../../../../core/utils/safe_cubit.dart';
import '../../domain/usecases/update_display_name_usecase.dart';
import '../../domain/usecases/update_profile_picture_usecase.dart';

part 'profile_state.dart';

class ProfileCubit extends SafeCubit<ProfileState> {
  final UpdateDisplayNameUseCase _updateDisplayNameUseCase;
  final UpdateProfilePictureUseCase _updateProfilePictureUseCase;

  ProfileCubit({
    required UpdateDisplayNameUseCase updateDisplayNameUseCase,
    required UpdateProfilePictureUseCase updateProfilePictureUseCase,
  })  : _updateDisplayNameUseCase = updateDisplayNameUseCase,
        _updateProfilePictureUseCase = updateProfilePictureUseCase,
        super(const ProfileInitial());

  Future<void> updateDisplayName(String newName) async {
    emit(const ProfileNameUpdating());
    final result = await _updateDisplayNameUseCase(newName);
    result.fold(
      (failure) => emit(ProfileError(failure.message)),
      (name) => emit(ProfileNameUpdateSuccess(name)),
    );
  }

  Future<void> updateProfilePicture() async {
    emit(const ProfilePhotoUpdating());
    final result = await _updateProfilePictureUseCase();
    result.fold(
      (failure) => emit(ProfileError(failure.message)),
      (url) {
        if (url.isEmpty) {
          emit(const ProfileInitial());
        } else {
          emit(ProfilePhotoUpdateSuccess(url));
        }
      },
    );
  }

  void reset() => emit(const ProfileInitial());
}