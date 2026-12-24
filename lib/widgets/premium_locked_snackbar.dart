import 'package:flutter/material.dart';

import '../l10n/app_language.dart';
import '../l10n/strings.dart';
import '../screens/support_screen.dart';

/// The standard "this is a Support-unlocked feature" toast, shown wherever
/// a locked chart/card/button is tapped (Stats screen's monthly/yearly
/// charts, yearly heatmap, top-dhikrs list, PDF export; the Home
/// dashboard's own top-dhikrs list). One shared implementation so every
/// locked feature reads and behaves identically:
/// - the message is centered, not squeezed into a side-by-side row with
///   the action (SnackBar's default layout), so it reads cleanly even
///   when it wraps to two lines;
/// - "Upgrade to Premium" is a real full-width button below the message,
///   not a small text action easy to miss or mistake for a dismiss
///   control — styled via the app's own [FilledButtonThemeData], so it
///   already reads navy-on-white in light mode and gold-on-charcoal in
///   dark mode with no color logic needed here;
/// - it auto-dismisses after a few seconds on its own, same as any
///   other SnackBar, so tapping around locked content never leaves a
///   stale toast sitting on screen (any new tap also clears it first).
void showPremiumLockedSnackbar(BuildContext context, AppLanguage lang, String messageKey) {
  final messenger = ScaffoldMessenger.of(context);
  messenger
    ..clearSnackBars()
    ..showSnackBar(SnackBar(
      duration: const Duration(seconds: 3),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            S.t(lang, messageKey),
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () {
                messenger.hideCurrentSnackBar();
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SupportScreen()),
                );
              },
              icon: const Icon(Icons.workspace_premium, size: 18),
              label: Text(S.t(lang, 'supportScreenTitle')),
            ),
          ),
        ],
      ),
    ));
}
