import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/utils/extensions.dart';
import 'build_profile_pic.dart';
import 'build_name_section.dart';

class ShowUserInfo extends StatefulWidget {
  const ShowUserInfo({super.key});

  @override
  State<ShowUserInfo> createState() => _ShowUserInfoState();
}

class _ShowUserInfoState extends State<ShowUserInfo> {
  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final colors = context.colors;

    if (user == null) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        BuildProfilePic(user: user),
        const SizedBox(height: 5),
        BuildNameSection(user: user),
        const SizedBox(height: 5),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            user.email ?? 'No email',
            style: TextStyle(
              fontSize: 16,
              color: colors.onSurface.withOpacity(0.6),
              fontFamily: AppConfig.fontFamily,
            ),
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 5),
      ],
    );
  }
}