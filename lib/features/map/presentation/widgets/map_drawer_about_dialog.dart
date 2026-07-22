import 'package:flutter/material.dart';
import '../../../../core/config/app_config.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/glass_container.dart';
import '../widgets/reating_dialog.dart' show kAppDialogBarrierColor;

void showMapDrawerAboutDialog(BuildContext context, ColorScheme colors) {
  showDialog(
    context: context,
    barrierColor: kAppDialogBarrierColor,
    useRootNavigator: false,
    builder: (dialogContext) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 190, horizontal: 25),
      child: GlassContainer(
        border: Border.all(color: colors.onSurface.withOpacity(0.3), width: 2),
        padding: const EdgeInsets.symmetric(horizontal: 55, vertical: 65),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Center(
              child: Text(
                'About Drift',
                style: TextStyle(
                  fontFamily: AppConfig.fontFamily,
                  color: colors.onSurface,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 25),
            Text(
              'Drift is a ride hailing app',
              style: TextStyle(
                  fontFamily: AppConfig.fontFamily, color: colors.onSurface),
            ),
            const SizedBox(height: 2),
            Text(
              'that lets you book rides, set your own price, and get matched with a driver',
              style: TextStyle(
                  fontFamily: AppConfig.fontFamily, color: colors.onSurface),
            ),
            const SizedBox(height: 2),
            Text(
              'all from a clean, fast interface.',
              style: TextStyle(
                  fontFamily: AppConfig.fontFamily, color: colors.onSurface),
            ),
            const SizedBox(height: 29),
            AppButton(
              text: 'OK',
              onTap: () => Navigator.pop(dialogContext),
            ),
          ],
        ),
      ),
    ),
  );
}
