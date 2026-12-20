import 'package:flutter/material.dart';

/// Wraps an [AppBar] so its own internal layout — where `leading` (back
/// button, hamburger menu) and `actions` end up — always resolves
/// left-to-right, even when the app's current language is Arabic (RTL).
///
/// Material's AppBar mirrors itself in RTL locales: `leading` moves to the
/// physical right and `actions` to the physical left, which is normally
/// correct, but navigation chrome like the back arrow and the hamburger
/// menu button should stay in the same physical spot regardless of
/// language — only the actual page content underneath should flip RTL for
/// Arabic, not the chrome around it.
class LtrAppBar extends StatelessWidget implements PreferredSizeWidget {
  final AppBar appBar;
  const LtrAppBar(this.appBar, {super.key});

  @override
  Size get preferredSize => appBar.preferredSize;

  @override
  Widget build(BuildContext context) {
    return Directionality(textDirection: TextDirection.ltr, child: appBar);
  }
}
