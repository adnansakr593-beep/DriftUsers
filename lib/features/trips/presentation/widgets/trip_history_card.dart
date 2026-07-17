import 'package:drift_app/features/trips/data/models/ride_active_trip_model.dart';
import 'package:flutter/material.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/utils/extensions.dart';

class TripHistoryCard extends StatelessWidget {
  final RiderActiveTripModel trip;
  const TripHistoryCard({super.key, required this.trip});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isCancelled = trip.status == 'cancelled';
    final statusColor =
        isCancelled ? Colors.redAccent : const Color(0xFF00C9A7);
    final date = trip.completedAt ?? trip.createdAt;

    // Always show the real, resolved destination address. If it's
    // missing, fall back to coordinates instead of a generic label.
    final destinationDisplay = trip.destinationName.isNotEmpty
        ? trip.destinationName
        : (trip.destination != null
            ? '${trip.destination!.latitude.toStringAsFixed(5)}, '
                '${trip.destination!.longitude.toStringAsFixed(5)}'
            : 'Destination');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.onSurface.withOpacity(0.15), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  isCancelled ? 'Cancelled' : 'Completed',
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                    fontFamily: AppConfig.fontFamily,
                  ),
                ),
              ),
              const Spacer(),
              if (date != null)
                Text(
                  date.formatted,
                  style: TextStyle(
                    color: colors.onSurface.withOpacity(0.4),
                    fontSize: 11,
                    fontFamily: AppConfig.fontFamily,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Column(
                children: [
                  const Icon(Icons.radio_button_checked,
                      color: Color(0xFF4285F4), size: 13),
                  Container(
                    width: 1.5,
                    height: 22,
                    color: colors.onSurface.withOpacity(0.2),
                  ),
                  const Icon(Icons.location_on_rounded,
                      color: Color(0xFFEA4335), size: 13),
                ],
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      trip.userLocation != null
                          ? '${trip.userLocation!.latitude.toStringAsFixed(4)}, ${trip.userLocation!.longitude.toStringAsFixed(4)}'
                          : 'Pickup location',
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        fontFamily: AppConfig.fontFamily,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      destinationDisplay,
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        fontFamily: AppConfig.fontFamily,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _MiniChip(
                icon: Icons.straighten_rounded,
                label: '${trip.distanceKm.toStringAsFixed(1)} km',
              ),
              const SizedBox(width: 8),
              _MiniChip(
                icon: Icons.timer_outlined,
                label: '${trip.durationMin.toStringAsFixed(0)} min',
              ),
              const SizedBox(width: 8),
              if (trip.hasDriver)
                Expanded(
                  child: _MiniChip(
                    icon: Icons.person_rounded,
                    label: trip.driverName ?? 'Driver',
                    truncate: true,
                  ),
                ),
              const Spacer(),
              Text(
                'EGP ${trip.offeredPrice.toStringAsFixed(0)}',
                style: const TextStyle(
                  color: Color(0xFF00C9A7),
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                  fontFamily: AppConfig.fontFamily,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool truncate;
  const _MiniChip(
      {required this.icon, required this.label, this.truncate = false});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final c = colors.onSurface.withOpacity(0.6);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: c.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: c),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: truncate ? TextOverflow.ellipsis : TextOverflow.clip,
              style: TextStyle(
                color: c,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                fontFamily: AppConfig.fontFamily,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
