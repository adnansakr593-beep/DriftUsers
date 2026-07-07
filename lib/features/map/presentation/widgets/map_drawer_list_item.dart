import 'package:flutter/material.dart';
import '../../../../core/config/app_config.dart';

class MapDrawerListItem extends StatelessWidget {
  final Widget? icon;
  final String title;
  final VoidCallback? onTap;
  final double? width;

  const MapDrawerListItem({
    super.key,
    this.icon,
    required this.title,
    this.onTap,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 75,
        width: width,
        margin: const EdgeInsets.only(bottom: 5, left: 25),
        decoration: BoxDecoration(
          color: colors.onSurface.withOpacity(0.3),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 10.0),
              child: Text(
                title,
                style: TextStyle(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  fontFamily: AppConfig.fontFamily,
                ),
              ),
            ),
            const SizedBox(width: 15),
            if (icon != null) icon!,
          ],
        ),
      ),
    );
  }
}