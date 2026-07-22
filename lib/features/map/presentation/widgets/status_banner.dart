import 'package:drift_app/core/const/const.dart';
import 'package:drift_app/features/map/presentation/widgets/status_info.dart';
import 'package:flutter/material.dart';

class StatusBanner extends StatelessWidget {
  final String status;
  const StatusBanner({super.key, required this.status});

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
              fontFamily: fontFamily,
            ),
          ),
        ],
      ),
    );
  }

  StatusInfo _statusInfo(String status) {
    switch (status) {
      case 'pending':
        return StatusInfo(
            icon: Icons.search_rounded,
            label: 'Searching for driver...',
            color: const Color(0xFF6C63FF));
      case 'accepted':
      case 'driverEnRoute':
        return StatusInfo(
            icon: Icons.directions_car_rounded,
            label: 'Driver is on the way',
            color: const Color(0xFF6C63FF));
      case 'arrived':
        return StatusInfo(
            icon: Icons.location_on_rounded,
            label: 'Driver has arrived!',
            color: const Color(0xFFFFBE0B));
      case 'inProgress':
        return StatusInfo(
            icon: Icons.play_circle_rounded,
            label: 'Trip in progress',
            color: const Color(0xFF00C9A7));
      case 'completed':
        return StatusInfo(
            icon: Icons.check_circle_rounded,
            label: 'Trip completed!',
            color: const Color(0xFF00C9A7));
      default:
        return StatusInfo(
            icon: Icons.info_rounded,
            label: status,
            color: const Color(0xFF4285F4));
    }
  }
}