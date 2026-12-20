import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A slim, brand-styled switch used everywhere in place of the stock
/// Material [Switch] / [SwitchListTile] control.
///
/// Follows Apple's own toggle: [CupertinoSwitch]'s native 51×31 track is
/// already thinner and more elongated than Material 3's fairly large,
/// chunky, generically-colored pill (which doesn't expose a size knob at
/// all, only a theme, and read as an unstyled/"default template" control
/// among the rest of this app's deliberately-branded navy/gold UI). Scaling
/// it down slightly makes it read as even more slender, and anchoring that
/// scale to the row's trailing edge (rather than its center) keeps the
/// switch glued to that edge as it shrinks — tucked in close, never
/// floating away from it with a gap.
class AppSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;

  const AppSwitch({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Transform.scale(
      scale: 0.84,
      alignment: Alignment.centerRight,
      child: CupertinoSwitch(
        value: value,
        onChanged: onChanged,
        activeTrackColor: isDark ? AppTheme.gold : AppTheme.navy,
        trackColor: isDark ? Colors.white24 : AppTheme.navy.withAlpha(56),
        thumbColor: Colors.white,
      ),
    );
  }
}
