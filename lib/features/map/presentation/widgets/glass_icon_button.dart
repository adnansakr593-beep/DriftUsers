import 'package:flutter/material.dart';

class GlassIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const GlassIconButton({
    super.key,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(19),
        color: Colors.white.withOpacity(0.05),
        border: Border.all(color: colors.onSurface.withOpacity(0.4), width: 1),
        boxShadow: [
          BoxShadow(
            color: colors.background.withOpacity(0.5),
            blurStyle: BlurStyle.inner,
          ),
        ],
      ),
      child: IconButton(
        onPressed: onTap,
        icon: Icon(icon, color: colors.onSurface),
      ),
    );
  }
}
