import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/strings.dart';
import '../state/locale_provider.dart';
import '../state/profile_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/dhikr_summary.dart';
import '../widgets/ltr_app_bar.dart';
import '../widgets/menu_button.dart';
import '../widgets/prayer_times_card.dart';
import 'missed_prayers_screen.dart';

/// The screen the raised center nav button ("Anasayfa") jumps to — a
/// dashboard, not the dhikr-picking list (that already has its own
/// "Zikirler" tab). Top to bottom: the day's prayer times, right under them
/// a missed-prayer (kaza) reminder when one exists, and the user's own dhikr
/// counts as charts.
class HomeDashboardScreen extends ConsumerWidget {
  const HomeDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    final pendingQada = ref.watch(pendingQadaCountProvider);

    return Scaffold(
      appBar: LtrAppBar(AppBar(
        leading: const MenuButton(),
        title: Text(S.t(lang, 'homeDashboardTitle')),
      )),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, AppTheme.navBarClearance),
        children: [
          const PrayerTimesCard(),
          if (pendingQada > 0) ...[
            const SizedBox(height: 10),
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const MissedPrayersScreen()),
              ),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.redAccent.withAlpha(28),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.redAccent.withAlpha(90)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.notification_important_outlined,
                        color: Colors.redAccent, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        pendingQada == 1
                            ? S.t(lang, 'qadaReminderOne')
                            : S.t(lang, 'qadaReminderMany', {'count': '$pendingQada'}),
                        style: const TextStyle(
                          color: Colors.redAccent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: Colors.redAccent, size: 18),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: 14),
          const DhikrSummary(),
        ],
      ),
    );
  }
}
