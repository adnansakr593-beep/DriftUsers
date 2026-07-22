import 'package:drift_app/features/map/presentation/widgets/reating_dialog.dart';
import 'package:drift_app/features/trips/presentation/cubit/trip_cubit.dart';
import 'package:flutter/material.dart';

void maybeShowRatingDialog(TripState tripState,
    Set<String> ratingDialogShownFor, bool mounted, BuildContext context) {
  if (tripState is! TripCompleted) return;
  final trip = tripState.trip;
  if (!trip.hasDriver) return;
  if (trip.driverRatingSubmitted) return;
  if (ratingDialogShownFor.contains(trip.id)) return;

  ratingDialogShownFor.add(trip.id);
  final capturedTheme = Theme.of(context);
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted) return;
    ratingDialog(
      context,
      tripId: trip.id,
      driverId: trip.driverId!,
      driverName: trip.driverName ?? 'your driver',
      theme: capturedTheme,
    );
  });
}
