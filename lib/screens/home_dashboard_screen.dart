import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_language.dart';
import '../l10n/ayah_verses.dart';
import '../l10n/content_translations.dart';
import '../l10n/strings.dart';
import '../models/dhikr.dart';
import '../models/divine_name.dart';
import '../state/bead_skin_provider.dart';
import '../state/locale_provider.dart';
import '../state/profile_providers.dart';
import '../state/providers.dart';
import '../state/stats_providers.dart';
import '../theme/app_theme.dart';
import '../utils/fake_stats.dart';
import '../widgets/ltr_app_bar.dart';
import '../widgets/menu_button.dart';
import '../widgets/prayer_times_card.dart';
import '../widgets/premium_locked_snackbar.dart';
import 'missed_prayers_screen.dart';

/// The screen the raised center nav button ("Anasayfa") jumps to — a
/// dashboard, not the dhikr-picking list (that already has its own
/// "Zikirler" tab). Shows what the user actually wants to see at a glance:
/// the day's prayer times, today's combined dhikr count, the most recently pulled dhikr, the
/// most-pulled dhikr of all time, a short list of the most-counted dhikrs,
/// a missed-prayer (kaza) reminder when one exists, and a short set of
/// verses on the virtue of dhikr.
class HomeDashboardScreen extends ConsumerWidget {
  const HomeDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dhikrs = ref.watch(dhikrListProvider);
    final lang = ref.watch(languageProvider);
    final pendingQada = ref.watch(pendingQadaCountProvider);
    // Everything here comes from dhikrStatsProvider rather than reading the
    // repository's fields directly — this screen stays mounted (it's one of
    // MainShell's IndexedStack children) rather than being rebuilt on every
    // tab switch, so without watching a provider that CounterScreen
    // actually invalidates on every tap, it kept showing whatever was true
    // the last time it happened to rebuild instead of the latest count.
    final stats = ref.watch(dhikrStatsProvider);

    // Every nameable dhikr a stats id could refer to — the "Zikirler" list's
    // own dhikrs plus the 99 Names of Allah (also recited from the same
    // counter screen, and included in every stats total too).
    final byId = {
      for (final d in [...dhikrs, ...divineNames.map((n) => n.toDhikr())]) d.id: d,
    };

    String labelFor(Dhikr d) {
      final label = ContentTranslations.dhikrTransliteration(d, lang);
      return label.isEmpty ? d.transliteration : label;
    }

    final lastDhikr = byId[stats.lastActiveDhikrId];
    final lastLabel = lastDhikr == null ? null : labelFor(lastDhikr);

    final topDhikrs = <({Dhikr dhikr, int total})>[
      for (final entry in stats.topDhikrs)
        if (byId[entry.key] case final d?) (dhikr: d, total: entry.value),
    ];
    final mostPulled = topDhikrs.isEmpty ? null : topDhikrs.first;
    // The gold-tint cards below (_StatTile, _AyahCard) keep a fixed light
    // background in both themes, so their navy text stays readable either
    // way — but text sitting straight on the scaffold body, or inside a
    // plain Card, needs to switch to something light in dark mode instead
    // of staying the same near-black green.
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isPremium = ref.watch(premiumUnlockedProvider);

    void showTopDhikrsLockedSnackbar() {
      showPremiumLockedSnackbar(context, lang, 'statsTopDhikrsPremiumLocked');
    }

    // Locked, this list is blurred rather than dimmed (see the Stack
    // below), which only hides a count's legibility, not its presence —
    // so it shows placeholder entries instead of the real ranking. A
    // dhikr's name isn't private, only how many times the user actually
    // recited it is, so these still pick real catalog dhikrs, just with
    // a fake count each (see utils/fake_stats.dart).
    final displayDhikrs = isPremium
        ? topDhikrs
        : <({Dhikr dhikr, int total})>[
            for (final entry in fakeRanking('homeTopDhikrs', byId.keys.toList()))
              if (byId[entry.key] case final d?) (dhikr: d, total: entry.value),
          ];

    return Scaffold(
      appBar: LtrAppBar(AppBar(
        leading: const MenuButton(),
        title: Text(S.t(lang, 'homeDashboardTitle')),
      )),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, AppTheme.navBarClearance),
        children: [
          const PrayerTimesCard(),
          const SizedBox(height: 14),
          _AyahCard(lang: lang),
          const SizedBox(height: 14),
          // The four at-a-glance numbers people actually check this screen
          // for — all-time total, today's total, the last dhikr pulled, and
          // the all-time favorite — as one even 2x2 table rather than a
          // lopsided row-plus-leftover-tile layout.
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  icon: Icons.all_inclusive,
                  label: S.t(lang, 'allTimeDhikrTotalLabel'),
                  value: '${stats.totalAllTime}',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatTile(
                  icon: Icons.auto_awesome,
                  label: S.t(lang, 'todayDhikrTotalLabel'),
                  value: '${stats.todayTotal}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  icon: Icons.history,
                  label: S.t(lang, 'lastDhikrLabel'),
                  value: lastLabel ?? '—',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatTile(
                  icon: Icons.emoji_events,
                  label: S.t(lang, 'mostPulledDhikrLabel'),
                  value: mostPulled == null
                      ? '—'
                      : '${labelFor(mostPulled.dhikr)} · ${mostPulled.total}',
                ),
              ),
            ],
          ),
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
          const SizedBox(height: 20),
          if (displayDhikrs.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                S.t(lang, 'noDhikrYetLabel'),
                style: TextStyle(
                  color: isDark ? Colors.white70 : AppTheme.charcoalNavy.withAlpha(170),
                ),
              ),
            )
          else ...[
            Text(
              S.t(lang, 'topDhikrsSection'),
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: isDark ? Colors.white70 : AppTheme.charcoalNavy.withAlpha(190),
                  ),
            ),
            const SizedBox(height: 6),
            Card(
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: isPremium ? null : showTopDhikrsLockedSnackbar,
                child: Stack(
                  children: [
                    _maybeBlur(
                      isLocked: !isPremium,
                      child: Column(
                        children: [
                          for (var i = 0; i < displayDhikrs.length; i++) ...[
                            if (i > 0) const Divider(height: 1),
                            ListTile(
                              dense: true,
                              leading: const CircleAvatar(
                                radius: 16,
                                backgroundColor: AppTheme.goldTint,
                                child: Icon(Icons.auto_awesome, size: 16, color: AppTheme.navy),
                              ),
                              title: Text(labelFor(displayDhikrs[i].dhikr)),
                              trailing: Text(
                                '${displayDhikrs[i].total}',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: isDark ? AppTheme.gold : AppTheme.navy,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (!isPremium)
                      Positioned(
                        top: 10,
                        right: 10,
                        child: Icon(
                          Icons.lock_outline,
                          size: 16,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatTile({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.goldTint,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppTheme.navy),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppTheme.charcoalNavy.withAlpha(170),
                      ),
                ),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700, color: AppTheme.navy),
                ),
              ],
            ),
          ),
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

/// Blurs and disables [child] when [isLocked] — the same locked-content
/// treatment `stats_screen.dart`'s cards use, reused here for the home
/// dashboard's own top-dhikrs list so a non-premium user never sees real
/// counts leak through, blurred or otherwise.
Widget _maybeBlur({required bool isLocked, required Widget child}) {
  if (!isLocked) return child;
  return IgnorePointer(
    child: ImageFiltered(
      imageFilter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6),
      child: child,
    ),
  );
}
