import 'package:flutter/material.dart';

/// Picks a stable color for a contact from their name, so the same
/// person always gets the same color.
Color avatarColorFor(String name) {
  const palette = [
    Color(0xFF6C8CFF), // blue
    Color(0xFF2ECC71), // green
    Color(0xFFFF8A5B), // orange
    Color(0xFFB57BFF), // purple
    Color(0xFFFF6B9A), // pink
    Color(0xFF2DD4D4), // teal
    Color(0xFFFFC857), // yellow
    Color(0xFFFF5C6C), // red
  ];
  if (name.isEmpty) return palette[0];

  var sum = 0;
  for (final unit in name.toLowerCase().codeUnits) {
    sum += unit;
  }
  return palette[sum % palette.length];
}