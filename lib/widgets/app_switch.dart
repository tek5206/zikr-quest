import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A slim, brand-styled switch used everywhere in place of the stock
/// Material [Switch] / [SwitchListTile] control.
///
/// The default Material 3 switch is a fairly large, chunky, generically-
/// colored pill (it doesn't expose a size knob at all, only a theme), which
/// read as an unstyled/"default template" control sitting among the rest of
/// this app's otherwise deliberately-branded navy/gold UI. [CupertinoSwitch]
/// has a thinner, more elongated track and a smaller thumb out of the box,
/// which reads as more deliberate here; a little extra right padding keeps
/// it from sitting flush against the trailing edge of its row.
class AppSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;

  const AppSwitch({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: Transform.scale(
        scale: 0.82,
        child: CupertinoSwitch(
          value: value,
          onChanged: onChanged,
          activeTrackColor: isDark ? AppTheme.gold : AppTheme.navy,
          trackColor: isDark ? Colors.white24 : AppTheme.navy.withAlpha(56),
          thumbColor: Colors.white,
        ),
      ),
    );
  }
}
