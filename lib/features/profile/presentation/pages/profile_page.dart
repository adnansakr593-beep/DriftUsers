import 'package:flutter/material.dart';
import '../../../../core/utils/extensions.dart';
import '../widgets/show_user_info.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});
  static const String id = 'profile_page';

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Scaffold(
      backgroundColor: colors.background,
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: const Center(
        child: ShowUserInfo(),
      ),
    );
  }
}