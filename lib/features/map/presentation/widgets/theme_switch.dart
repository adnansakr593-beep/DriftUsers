// ignore: library_prefixes
import 'package:drift_app/core/const/const.dart' as AppConfig;
import 'package:flutter/material.dart';

class ThemeSwitch extends StatelessWidget {
  final bool isDark;
  final void Function(bool)? onChanged;
  const ThemeSwitch({super.key, required this.isDark, this.onChanged});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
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
            onChanged: onChanged,
            activeColor: colors.background,
          ),
        ],
      ),
    );
  }
}
