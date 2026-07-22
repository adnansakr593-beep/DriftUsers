import 'package:drift_app/core/const/const.dart';
import 'package:drift_app/features/trips/data/models/ride_active_trip_model.dart';
import 'package:flutter/material.dart';

class EtaRow extends StatelessWidget {
  final RiderActiveTripModel trip;
  const EtaRow({super.key, required this.trip});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final eta = trip.etaMinutes;
    final dist = trip.remainingDistanceKm;
    if (eta == null || dist == null) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: colors.primary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.timer_outlined, size: 14, color: colors.primary),
          const SizedBox(width: 6),
          Text(
            'ETA $eta min • ${dist.toStringAsFixed(1)} km away',
            style: TextStyle(
              color: colors.primary,
              fontWeight: FontWeight.w700,
              fontSize: 12,
              fontFamily: fontFamily,
            ),
          ),
        ],
      ),
    );
  }
}