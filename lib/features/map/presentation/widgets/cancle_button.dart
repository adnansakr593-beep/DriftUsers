import 'package:flutter/material.dart';

import '../../../../core/config/app_config.dart';

class CancelButton extends StatelessWidget {
  final VoidCallback onCancel;
  const CancelButton({super.key, required this.onCancel});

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