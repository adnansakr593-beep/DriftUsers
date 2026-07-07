import 'package:flutter/material.dart';

class CachedAvatar extends StatelessWidget {
  final String? photoUrl;
  final String? displayName;
  final double radius;

  const CachedAvatar({
    super.key,
    this.photoUrl,
    this.displayName,
    this.radius = 20,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final initials = _initials(displayName);

    return CircleAvatar(
      radius: radius,
      backgroundColor: colors.surface,
      child: photoUrl != null
          ? ClipOval(
              child: Image.network(
                photoUrl!,
                width: radius * 2,
                height: radius * 2,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _fallback(initials, colors),
              ),
            )
          : _fallback(initials, colors),
    );
  }

  Widget _fallback(String initials, ColorScheme colors) {
    if (initials.isNotEmpty) {
      return Text(
        initials,
        style: TextStyle(
          color: colors.onSurface,
          fontWeight: FontWeight.bold,
          fontSize: radius * 0.7,
        ),
      );
    }
    return Icon(Icons.person_rounded, color: colors.onSurface, size: radius);
  }

  String _initials(String? name) {
    if (name == null || name.isEmpty) return '';
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name[0].toUpperCase();
  }
}