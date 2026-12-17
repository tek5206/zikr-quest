import 'package:flutter/material.dart';

/// The real Daily Evrad app icon (gold tasbih on navy), as a rounded-square
/// image — used anywhere the app shows its own logo in-app (About screen,
/// the "Create your account" screen), instead of a generic placeholder
/// icon. The source PNG already has the navy background baked in (it's the
/// same artwork used for the actual home-screen app icon), so this just
/// clips it to rounded corners rather than tinting or compositing it.
class AppLogo extends StatelessWidget {
  final double size;
  final double borderRadius;

  const AppLogo({super.key, this.size = 76, double? borderRadius})
      : borderRadius = borderRadius ?? size * 0.26;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image.asset(
        'assets/icons/app_logo.png',
        width: size,
        height: size,
        fit: BoxFit.cover,
      ),
    );
  }
}
