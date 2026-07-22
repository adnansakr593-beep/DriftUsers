import 'package:drift_app/core/const/const.dart';
import 'package:drift_app/features/trips/presentation/cubit/trip_cubit.dart';
import 'package:drift_app/shared/widgets/app_button.dart';
import 'package:drift_app/shared/widgets/glass_container.dart';
import 'package:flutter/material.dart';

Future<void> showCancelRideConfirm(
  BuildContext context,
  ColorScheme colors,
  TripCubit tripCubit,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      child: GlassContainer(
        border: Border.all(
          color: colors.onSurface.withOpacity(0.3),
          width: 2,
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Cancel trip?',
              style: TextStyle(
                color: colors.onSurface,
                fontFamily: fontFamily,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Are you sure you want to cancel this trip?',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colors.onSurface.withOpacity(.7),
                fontFamily: fontFamily,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    text: 'No',
                    fontSize: 14,
                    onTap: () => Navigator.pop(ctx, false),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: AppButton(
                    text: 'Yes, Cancel',
                    fontSize: 14,
                    textColor: Colors.redAccent,
                    onTap: () => Navigator.pop(ctx, true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );

  if (confirmed == true) {
    await tripCubit.cancelRequest();
  }
}