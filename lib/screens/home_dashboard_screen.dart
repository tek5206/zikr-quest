import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_language.dart';
import '../l10n/ayah_verses.dart';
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
/// a missed-prayer (kaza) reminder when one exists, a short set of verses on
/// the virtue of dhikr, and the user's own dhikr counts as charts.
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
          _AyahCard(lang: lang),
          const SizedBox(height: 14),
          const DhikrSummary(),
        ],
      ),
    );
  }
}

/// The 3 verses on the virtue of dhikr, localized per app language (see
/// [ayahVerses] for why Arabic shows the actual Qur'anic text rather than a
/// translation of a translation).
class _AyahCard extends StatelessWidget {
  final AppLanguage lang;
  const _AyahCard({required this.lang});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.goldTint,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // A short, inviting heading above the verses — meant to pull the
          // reader in rather than just label the section "verses".
          Row(
            children: [
              const Icon(Icons.auto_awesome, size: 16, color: AppTheme.ochre),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  S.t(lang, 'ayahCardHookTitle'),
                  textDirection: lang.code == 'ar' ? TextDirection.rtl : TextDirection.ltr,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: AppTheme.navy,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // The verse list has grown well beyond what fits on screen at
          // once, so it scrolls within its own fixed-height area instead of
          // stretching the whole dashboard — the heading above stays put
          // while the user scrolls through the verses.
          SizedBox(
            height: 230,
            child: Scrollbar(
              child: ListView.separated(
                padding: EdgeInsets.zero,
                itemCount: ayahVerses.length,
                separatorBuilder: (_, __) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Divider(height: 1, color: AppTheme.navy.withAlpha(30)),
                ),
                itemBuilder: (context, i) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '"${ayahVerses[i].localizedText(lang)}"',
                      textDirection: lang.code == 'ar' ? TextDirection.rtl : TextDirection.ltr,
                      textAlign: lang.code == 'ar' ? TextAlign.right : TextAlign.left,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontStyle: FontStyle.italic,
                            color: AppTheme.charcoalNavy,
                            height: 1.35,
                          ),
                    ),
                    const SizedBox(height: 3),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        '— ${ayahVerses[i].localizedCitation(lang)}',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: AppTheme.ochre,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
