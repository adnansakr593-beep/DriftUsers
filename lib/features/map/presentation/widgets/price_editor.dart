import 'package:drift_app/features/map/data/models/mode_info.dart';
import 'package:flutter/material.dart';

class PriceArrowBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const PriceArrowBtn({
    super.key,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: color, size: 22),
      ),
    );
  }
}

class PriceEditor extends StatelessWidget {
  final double price;
  final double basePriceKm;
  final void Function() onTapPlus;
  final void Function() onTapMinus;
  final ModeInfo mode;
  final bool enabled;

  const PriceEditor({
    super.key,
    required this.price,
    required this.basePriceKm,
    required this.onTapPlus,
    required this.onTapMinus,
    required this.mode,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AnimatedOpacity(
      duration: const Duration(milliseconds: 250),
      opacity: enabled ? 1.0 : 0.5,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(19),
          color: Colors.white.withOpacity(0.05),
          border: Border.all(
              color: colors.onSurface.withOpacity(0.4), width: 1),
          boxShadow: [
            BoxShadow(
              color: colors.background.withOpacity(0.5),
              blurStyle: BlurStyle.inner,
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    enabled ? 'Offer Price' : 'Offer Price (locked)',
                    style: TextStyle(
                      color: colors.onSurface.withOpacity(0.5),
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'EGP ${price.toStringAsFixed(0)}',
                    style: TextStyle(
                      color: colors.onSurface,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  Text(
                    '${basePriceKm.toStringAsFixed(1)} EGP/km  •  '
                    '${enabled ? 'tap ↑↓ to adjust' : 'cancel trip to edit'}',
                    style: TextStyle(
                      color: colors.onSurface.withOpacity(0.35),
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
            if (enabled)
              Column(
                children: [
                  PriceArrowBtn(
                    icon: Icons.keyboard_arrow_up_rounded,
                    color: mode.color,
                    onTap: onTapPlus,
                  ),
                  const SizedBox(height: 6),
                  PriceArrowBtn(
                    icon: Icons.keyboard_arrow_down_rounded,
                    color: Colors.redAccent,
                    onTap: onTapMinus,
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}