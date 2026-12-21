import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The current user's own circular avatar — their initials (first letter of
/// up to their first 3 names, e.g. "Taha Enes Kon" -> "TEK"; a one-word name
/// or an email falls back to just its first letter, same as before) on a
/// navy fill. In dark mode it also gets a thin gold ring: without one, the
/// navy circle reads as almost the same shade as the dark card it sits on.
class InitialsAvatar extends StatelessWidget {
  final String name;
  final double radius;

  const InitialsAvatar({super.key, required this.name, this.radius = 26});

  static String initialsFor(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '?';
    final words = trimmed.split(RegExp(r'\s+'));
    if (words.length < 2) return trimmed.substring(0, 1).toUpperCase();
    return words.take(3).map((w) => w.substring(0, 1).toUpperCase()).join();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final avatar = CircleAvatar(
      radius: radius,
      backgroundColor: AppTheme.navy,
      child: Text(
        initialsFor(name),
        style: TextStyle(
          fontSize: radius * 0.72,
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
    if (!isDark) return avatar;
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppTheme.gold, width: 2),
      ),
      child: avatar,
    );
  }
}
