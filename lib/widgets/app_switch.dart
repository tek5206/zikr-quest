import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A smaller, brand-styled switch used everywhere in place of the stock
/// Material [Switch] / [SwitchListTile] control.
///
/// The default Material 3 switch is a fairly large, generically-colored
/// pill (it doesn't expose a size knob at all, only a theme), which read as
/// an unstyled/"default template" control sitting among the rest of this
/// app's otherwise deliberately-branded navy/gold UI. [Transform.scale]
/// shrinks it visually (there is no official smaller variant), and explicit
/// flat navy/gold colors (no outline, solid track) replace Material 3's
/// default scheme-tinted look.
class AppSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;

  const AppSwitch({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Transform.scale(
      scale: 0.8,
      child: Switch(
        value: value,
        onChanged: onChanged,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        trackOutlineColor: const MaterialStatePropertyAll(Colors.transparent),
        activeColor: Colors.white,
        activeTrackColor: isDark ? AppTheme.gold : AppTheme.navy,
        inactiveThumbColor: Colors.white,
        inactiveTrackColor: isDark ? Colors.white24 : AppTheme.navy.withAlpha(56),
      ),
    );
  }
}
