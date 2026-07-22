import 'package:drift_app/core/const/const.dart' as AppConfig;
import 'package:drift_app/features/trips/data/models/ride_active_trip_model.dart';
import 'package:flutter/material.dart';

class TripInfoRow extends StatelessWidget {
  final RiderActiveTripModel trip;
  final ColorScheme colors;
  const TripInfoRow({super.key, required this.trip, required this.colors});

  @override
  Widget build(BuildContext context) {
    final displayName = trip.destinationName.isNotEmpty
        ? trip.destinationName
        : (trip.destination != null
            ? '${trip.destination!.latitude.toStringAsFixed(5)}, '
                '${trip.destination!.longitude.toStringAsFixed(5)}'
            : 'Destination');

    return Row(
      children: [
        const Icon(Icons.location_on_rounded,
            color: Color(0xFFEA4335), size: 16),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            displayName,
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              fontFamily: AppConfig.fontFamily,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}