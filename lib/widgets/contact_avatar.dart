import 'package:flutter/material.dart';
import '../theme/avatar_colors.dart';

/// Round avatar with the contact's initial, in a color based on their name.
class ContactAvatar extends StatelessWidget {
  final String name;
  final double radius;

  const ContactAvatar({super.key, required this.name, this.radius = 22});

  @override
  Widget build(BuildContext context) {
    final color = avatarColorFor(name);
    return CircleAvatar(
      radius: radius,
      backgroundColor: color.withValues(alpha: 0.18),
      child: Text(
        name.isEmpty ? '?' : name[0].toUpperCase(),
        style: TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: radius * 0.8,
          color: color,
        ),
      ),
    );
  }
}