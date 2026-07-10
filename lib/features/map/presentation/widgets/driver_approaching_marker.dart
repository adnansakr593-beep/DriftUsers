import 'package:flutter/material.dart';

class DriverApproachingMarker extends StatelessWidget {
  const DriverApproachingMarker({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF00C9A7).withOpacity(0.2),
          ),
        ),
        Container(
          width: 30,
          height: 30,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xFF00C9A7),
          ),
          child: const Icon(
            Icons.directions_car_rounded,
            color: Colors.white,
            size: 16,
          ),
        ),
      ],
    );
  }
}