import 'package:drift_app/core/const/const.dart' as AppConfig;
import 'package:drift_app/features/trips/data/models/ride_active_trip_model.dart';
import 'package:flutter/material.dart';

class DriverCard extends StatelessWidget {
  final RiderActiveTripModel trip;
  final ColorScheme colors;
  const DriverCard({super.key, required this.trip, required this.colors});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface.withOpacity(0.4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.onSurface.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: colors.surface,
                backgroundImage: trip.driverPhoto != null
                    ? NetworkImage(trip.driverPhoto!)
                    : null,
                child: trip.driverPhoto == null
                    ? Icon(Icons.person_rounded,
                        color: colors.onSurface, size: 26)
                    : null,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      trip.driverName ?? 'Driver',
                      style: TextStyle(
                        color: colors.onSurface,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                        fontFamily: AppConfig.fontFamily,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(Icons.star_rounded,
                            color: Color(0xFFFFBE0B), size: 14),
                        const SizedBox(width: 3),
                        Text(
                          trip.driverRating.toStringAsFixed(1),
                          style: TextStyle(
                            color: colors.onSurface.withOpacity(0.7),
                            fontSize: 12,
                            fontFamily: AppConfig.fontFamily,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${trip.vehicleModel ?? ''} • ${trip.vehiclePlate ?? ''}',
                          style: TextStyle(
                            color: colors.onSurface.withOpacity(0.5),
                            fontSize: 12,
                            fontFamily: AppConfig.fontFamily,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  Text(
                    'EGP ${trip.offeredPrice.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: Color(0xFF00C9A7),
                      fontWeight: FontWeight.w800,
                      fontSize: 18,
                      fontFamily: AppConfig.fontFamily,
                    ),
                  ),
                  Text(
                    trip.tripMode,
                    style: TextStyle(
                      color: colors.onSurface.withOpacity(0.4),
                      fontSize: 10,
                      fontFamily: AppConfig.fontFamily,
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (trip.driverPhone != null &&
              trip.driverPhone!.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: colors.onSurface.withOpacity(0.06),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(Icons.phone_rounded,
                      color: colors.onSurface.withOpacity(0.7), size: 15),
                  const SizedBox(width: 8),
                  Text(
                    trip.driverPhone!,
                    style: TextStyle(
                      color: colors.onSurface,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      fontFamily: AppConfig.fontFamily,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}