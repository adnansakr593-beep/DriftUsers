import 'package:drift_app/core/const/const.dart';
import 'package:flutter/material.dart';

class MiniChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool truncate;
  const MiniChip(
      {super.key,
      required this.icon,
      required this.label,
      this.truncate = false});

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
                fontFamily: fontFamily,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
