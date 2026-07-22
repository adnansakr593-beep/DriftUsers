import 'package:drift_app/features/map/presentation/widgets/cancle_button.dart';
import 'package:drift_app/features/map/presentation/widgets/completed_button.dart';
import 'package:drift_app/features/map/presentation/widgets/driver_card.dart';
import 'package:drift_app/features/map/presentation/widgets/eta_row.dart';
import 'package:drift_app/features/map/presentation/widgets/status_banner.dart';
import 'package:drift_app/features/map/presentation/widgets/trip_info_row.dart';
import 'package:drift_app/features/trips/data/models/ride_active_trip_model.dart';
import 'package:flutter/material.dart';
import '../../../../features/trips/presentation/cubit/trip_cubit.dart';
import '../../../../shared/widgets/glass_container.dart';

class RiderActiveTripSheet extends StatelessWidget {
  final RiderActiveTripModel trip;
  final VoidCallback onCancel;
  final TripState tripState;

  const RiderActiveTripSheet({
    super.key,
    required this.trip,
    required this.onCancel,
    required this.tripState,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return GlassContainer(
      top: BorderSide(color: colors.onSurface.withOpacity(0.3), width: 1),
      left: BorderSide(color: colors.onSurface.withOpacity(0.3), width: 1),
      right: BorderSide(color: colors.onSurface.withOpacity(0.3), width: 1),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: colors.onSurface.withOpacity(0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          StatusBanner(status: trip.status),
          if (trip.status == 'driverEnRoute' ||
              trip.status == 'accepted' ||
              trip.status == 'inProgress') ...[
            const SizedBox(height: 10),
            EtaRow(trip: trip),
          ],
          const SizedBox(height: 16),
          if (trip.hasDriver) DriverCard(trip: trip, colors: colors),
          const SizedBox(height: 14),
          TripInfoRow(trip: trip, colors: colors),
          const SizedBox(height: 16),
          if (tripState is TripCompleted)
            CompletedButtons(onDone: onCancel, colors: colors)
          else if (tripState is TripDriverAccepted)
            CancelButton(onCancel: onCancel),
        ],
      ),
    );
  }
}
