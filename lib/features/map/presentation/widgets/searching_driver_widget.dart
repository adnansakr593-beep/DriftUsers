import 'package:drift_app/features/map/data/models/mode_info.dart';
import 'package:flutter/material.dart';

class SearchingDriverWidget extends StatelessWidget {
  final AnimationController pulseController;
  final double price;
  final ModeInfo mode;
  final bool isLoading;
  final VoidCallback? onCancel;

  const SearchingDriverWidget({
    super.key,
    required this.pulseController,
    required this.price,
    required this.mode,
    this.isLoading = false,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Column(
        children: [
          AnimatedBuilder(
            animation: pulseController,
            builder: (_, __) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 18),
                decoration: BoxDecoration(
                  color: mode.color.withOpacity(
                    0.08 + pulseController.value * 0.07,
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: mode.color.withOpacity(
                      0.3 + pulseController.value * 0.3,
                    ),
                    width: 1.5,
                  ),
                ),
                child: Column(
                  children: [
                    if (isLoading)
                      SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: mode.color,
                        ),
                      )
                    else
                      SizedBox(
                        width: 32,
                        height: 32,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          color: mode.color,
                        ),
                      ),
                    const SizedBox(height: 12),
                    Text(
                      isLoading
                          ? 'Sending request...'
                          : 'Searching for drivers nearby...',
                      style: TextStyle(
                        color: colors.onSurface,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Offer: EGP ${price.toStringAsFixed(0)}',
                      style: TextStyle(
                        color: mode.color,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Drivers within 15km are notified',
                      style: TextStyle(
                        color: colors.onSurface.withOpacity(0.4),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 10),
          GestureDetector(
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
                  'Cancel Request',
                  style: TextStyle(
                    color: Colors.redAccent,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}