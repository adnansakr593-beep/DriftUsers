import 'package:drift_app/core/const/const.dart' as AppConfig;
import 'package:flutter/material.dart';

class CompletedButtons extends StatelessWidget {
  final VoidCallback onDone;
  final ColorScheme colors;
  const CompletedButtons({super.key, required this.onDone, required this.colors});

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
