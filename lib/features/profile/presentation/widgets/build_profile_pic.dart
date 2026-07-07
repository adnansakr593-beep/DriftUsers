import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/utils/extensions.dart';
import '../cubit/profile_cubit.dart';

class BuildProfilePic extends StatelessWidget {
  final User user;
  const BuildProfilePic({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return BlocBuilder<ProfileCubit, ProfileState>(
      builder: (context, profileState) {
        final isUpdating = profileState is ProfilePhotoUpdating;
        final photoUrl = profileState is ProfilePhotoUpdateSuccess
            ? profileState.photoUrl
            : user.photoURL;

        return Stack(
          children: [
            Container(
              height: 120,
              width: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.surface,
                border: Border.all(color: colors.onSurface, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: colors.onSurface.withOpacity(0.6),
                    blurRadius: 15,
                    spreadRadius: 3,
                  ),
                ],
              ),
              child: ClipOval(
                child: photoUrl != null
                    ? Image.network(
                        photoUrl,
                        fit: BoxFit.cover,
                        key: ValueKey(photoUrl),
                        loadingBuilder: (context, child, progress) {
                          if (progress == null) return child;
                          return Center(
                            child: CircularProgressIndicator(
                              value: progress.expectedTotalBytes != null
                                  ? progress.cumulativeBytesLoaded /
                                      progress.expectedTotalBytes!
                                  : null,
                              strokeWidth: 2,
                            ),
                          );
                        },
                        errorBuilder: (_, __, ___) => Icon(
                          Icons.person,
                          size: 60,
                          color: colors.onSurface,
                        ),
                      )
                    : Icon(Icons.person, size: 60, color: colors.onSurface),
              ),
            ),
            if (isUpdating)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.surface.withOpacity(0.8),
                  ),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: colors.onSurface,
                      strokeWidth: 3,
                    ),
                  ),
                ),
              ),
            Positioned(
              bottom: 0,
              right: 0,
              child: Semantics(
                label: 'Change profile picture',
                button: true,
                child: Material(
                  color: colors.primary,
                  borderRadius: BorderRadius.circular(20),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: isUpdating
                        ? null
                        : () =>
                            context.read<ProfileCubit>().updateProfilePicture(),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        color: colors.surface,
                        border:
                            Border.all(color: colors.background, width: 3),
                      ),
                      child: Icon(
                        Icons.camera_alt,
                        size: 20,
                        color: colors.onSurface,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}