// ignore_for_file: deprecated_member_use

import 'package:drift_app/features/map/presentation/widgets/map_drawer_about_dialog.dart';
import 'package:drift_app/features/map/presentation/widgets/map_drawer_list_item.dart';
import 'package:drift_app/features/map/presentation/widgets/map_drawer_logout.dart';
import 'package:drift_app/features/profile/presentation/pages/history_page.dart';
import 'package:drift_app/features/profile/presentation/widgets/show_user_info.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../shared/widgets/glass_container.dart';

class MapDrawer extends StatelessWidget {
  const MapDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return GlassContainer(
      top: BorderSide(color: colors.onSurface.withOpacity(0.3), width: 1),
      bottom: BorderSide(color: colors.onSurface.withOpacity(0.3), width: 1),
      left: BorderSide(color: colors.onSurface.withOpacity(0.3), width: 1),
      padding: const EdgeInsets.only(left: 55, top: 31, bottom: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          const ShowUserInfo(),
          BlocBuilder<ThemeCubit, ThemeState>(
            builder: (context, themeState) {
              final isDark = themeState.themeMode == ThemeMode.dark;
              return _ThemeSwitch(isDark: isDark);
            },
          ),
          MapDrawerListItem(
            title: 'History',
            width: 220,
            icon: Icon(Icons.history,
                color: colors.onSurface.withOpacity(0.8), size: 30),
            onTap: () => Navigator.pushNamed(context, HistoryPage.id),
          ),
          MapDrawerListItem(
            title: 'About',
            width: 220,
            icon: Icon(Icons.info_outline_rounded,
                color: colors.onSurface.withOpacity(0.8), size: 30),
            onTap: () => showMapDrawerAboutDialog(context, colors),
          ),
          MapDrawerListItem(
            width: 220,
            title: 'Log Out',
            onTap: () => confirmMapDrawerLogOut(context, colors),
            icon: Icon(Icons.logout_rounded,
                color: colors.onSurface.withOpacity(0.8), size: 30),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _ThemeSwitch extends StatelessWidget {
  final bool isDark;
  const _ThemeSwitch({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      height: 75,
      width: 220,
      margin: const EdgeInsets.only(bottom: 5, left: 25),
      decoration: BoxDecoration(
        color: colors.onSurface.withOpacity(0.3),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 25.0),
            child: Text(
              isDark ? 'Dark Mode' : 'Light Mode',
              style: TextStyle(
                color: colors.onSurface,
                fontWeight: FontWeight.w600,
                fontSize: 16,
                fontFamily: AppConfig.fontFamily,
              ),
            ),
          ),
          Switch(
            value: isDark,
            onChanged: (value) =>
                context.read<ThemeCubit>().toggleTheme(value),
            activeColor: colors.background,
          ),
        ],
      ),
    );
  }
}