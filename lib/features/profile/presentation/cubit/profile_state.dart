part of 'profile_cubit.dart';

abstract class ProfileState extends Equatable {
  const ProfileState();
  @override
  List<Object?> get props => [];
}

class ProfileInitial extends ProfileState {
  const ProfileInitial();
}

class ProfileNameUpdating extends ProfileState {
  const ProfileNameUpdating();
}

class ProfilePhotoUpdating extends ProfileState {
  const ProfilePhotoUpdating();
}

class ProfileNameUpdateSuccess extends ProfileState {
  final String displayName;
  const ProfileNameUpdateSuccess(this.displayName);
  @override
  List<Object?> get props => [displayName];
}

class ProfilePhotoUpdateSuccess extends ProfileState {
  final String photoUrl;
  const ProfilePhotoUpdateSuccess(this.photoUrl);
  @override
  List<Object?> get props => [photoUrl];
}

class ProfileError extends ProfileState {
  final String message;
  const ProfileError(this.message);
  @override
  List<Object?> get props => [message];
}