import 'package:drift_app/features/trips/data/models/ride_active_trip_model.dart';
import 'package:flutter/material.dart';
import '../../../../core/config/app_config.dart';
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
          _StatusBanner(status: trip.status),
          if (trip.status == 'driverEnRoute' ||
              trip.status == 'accepted' ||
              trip.status == 'inProgress') ...[
            const SizedBox(height: 10),
            _EtaRow(trip: trip),
          ],
          const SizedBox(height: 16),
          if (trip.hasDriver) _DriverCard(trip: trip, colors: colors),
          const SizedBox(height: 14),
          _TripInfoRow(trip: trip, colors: colors),
          const SizedBox(height: 16),
          if (tripState is TripCompleted)
            _CompletedButtons(onDone: onCancel, colors: colors)
          else if (tripState is TripDriverAccepted)
            _CancelButton(onCancel: onCancel),
        ],
      ),
    );
  }
}

class _EtaRow extends StatelessWidget {
  final RiderActiveTripModel trip;
  const _EtaRow({required this.trip});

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
              fontFamily: AppConfig.fontFamily,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  final String status;
  const _StatusBanner({required this.status});

  @override
  Widget build(BuildContext context) {
    // ignore: unused_local_variable
    final colors = Theme.of(context).colorScheme;
    final info = _statusInfo(status);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: info.color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: info.color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(info.icon, color: info.color, size: 16),
          const SizedBox(width: 8),
          Text(
            info.label,
            style: TextStyle(
              color: info.color,
              fontWeight: FontWeight.w700,
              fontSize: 13,
              fontFamily: AppConfig.fontFamily,
            ),
          ),
        ],
      ),
    );
  }

  _StatusInfo _statusInfo(String status) {
    switch (status) {
      case 'pending':
        return _StatusInfo(
            icon: Icons.search_rounded,
            label: 'Searching for driver...',
            color: const Color(0xFF6C63FF));
      case 'accepted':
      case 'driverEnRoute':
        return _StatusInfo(
            icon: Icons.directions_car_rounded,
            label: 'Driver is on the way',
            color: const Color(0xFF6C63FF));
      case 'arrived':
        return _StatusInfo(
            icon: Icons.location_on_rounded,
            label: 'Driver has arrived!',
            color: const Color(0xFFFFBE0B));
      case 'inProgress':
        return _StatusInfo(
            icon: Icons.play_circle_rounded,
            label: 'Trip in progress',
            color: const Color(0xFF00C9A7));
      case 'completed':
        return _StatusInfo(
            icon: Icons.check_circle_rounded,
            label: 'Trip completed!',
            color: const Color(0xFF00C9A7));
      default:
        return _StatusInfo(
            icon: Icons.info_rounded,
            label: status,
            color: const Color(0xFF4285F4));
    }
  }
}

class _StatusInfo {
  final IconData icon;
  final String label;
  final Color color;
  _StatusInfo({required this.icon, required this.label, required this.color});
}

class _DriverCard extends StatelessWidget {
  final RiderActiveTripModel trip;
  final ColorScheme colors;
  const _DriverCard({required this.trip, required this.colors});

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
          if (trip.driverPhone != null && trip.driverPhone!.trim().isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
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

class _TripInfoRow extends StatelessWidget {
  final RiderActiveTripModel trip;
  final ColorScheme colors;
  const _TripInfoRow({required this.trip, required this.colors});

  @override
  Widget build(BuildContext context) {
    // The destination text must always reflect the real, resolved
    // address (driver-facing). If it's missing for any reason, fall back
    // to the raw coordinates rather than a generic label like
    // "Destination".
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

class _CancelButton extends StatelessWidget {
  final VoidCallback onCancel;
  const _CancelButton({required this.onCancel});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onCancel,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.red.withOpacity(0.1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.red.withOpacity(0.3)),
        ),
        child: const Center(
          child: Text(
            'Cancel Trip',
            style: TextStyle(
              color: Colors.redAccent,
              fontWeight: FontWeight.w700,
              fontSize: 15,
              fontFamily: AppConfig.fontFamily,
            ),
          ),
        ),
      ),
    );
  }
}

class _CompletedButtons extends StatelessWidget {
  final VoidCallback onDone;
  final ColorScheme colors;
  const _CompletedButtons({required this.onDone, required this.colors});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onDone,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF00C9A7).withOpacity(0.15),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF00C9A7).withOpacity(0.4)),
        ),
        child: const Center(
          child: Text(
            'Done',
            style: TextStyle(
              color: Color(0xFF00C9A7),
              fontWeight: FontWeight.w700,
              fontSize: 15,
              fontFamily: AppConfig.fontFamily,
            ),
          ),
        ),
      ),
    );
  }
}