import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_language.dart';
import '../l10n/ayah_verses.dart';
import '../l10n/content_translations.dart';
import '../l10n/strings.dart';
import '../models/dhikr.dart';
import '../models/divine_name.dart';
import '../state/locale_provider.dart';
import '../state/profile_providers.dart';
import '../state/providers.dart';
import '../theme/app_theme.dart';
import '../widgets/ltr_app_bar.dart';
import '../widgets/menu_button.dart';
import 'prayer_tracker_screen.dart';

/// The screen the raised center nav button ("Anasayfa") jumps to — a
/// dashboard, not the dhikr-picking list (that already has its own
/// "Zikirler" tab). Shows what the user actually wants to see at a glance:
/// today's combined dhikr count, the most recently pulled dhikr, the
/// most-pulled dhikr of all time, a short list of the most-counted dhikrs,
/// a missed-prayer (kaza) reminder when one exists, and a short set of
/// verses on the virtue of dhikr.
class HomeDashboardScreen extends ConsumerWidget {
  const HomeDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(dhikrRepositoryProvider);
    final dhikrs = ref.watch(dhikrListProvider);
    final lang = ref.watch(languageProvider);
    final pendingQada = ref.watch(pendingQadaCountProvider);

    String labelFor(Dhikr d) {
      final label = ContentTranslations.dhikrTransliteration(d, lang);
      return label.isEmpty ? d.transliteration : label;
    }

    String? lastLabel;
    final lastId = repo.lastActiveDhikrId;
    if (lastId != null) {
      final all = [...dhikrs, ...divineNames.map((n) => n.toDhikr())];
      for (final d in all) {
        if (d.id == lastId) {
          lastLabel = labelFor(d);
          break;
        }
      }
    }

    // Built-in + custom dhikrs only (the same scope as the "Zikirler" tab's
    // own list) that have ever been counted at least once, most-pulled first.
    final counted = dhikrs
        .map((d) => (dhikr: d, total: repo.totalFor(d.id)))
        .where((e) => e.total > 0)
        .toList()
      ..sort((a, b) => b.total.compareTo(a.total));
    final topDhikrs = counted.take(5).toList();
    final mostPulled = topDhikrs.isEmpty ? null : topDhikrs.first;

    return Scaffold(
      appBar: LtrAppBar(AppBar(
        leading: const MenuButton(),
        title: Text(S.t(lang, 'homeDashboardTitle')),
      )),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, AppTheme.navBarClearance),
        children: [
          _AyahCard(lang: lang),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  icon: Icons.auto_awesome,
                  label: S.t(lang, 'todayDhikrTotalLabel'),
                  value: '${repo.todayTotalAll}',
                ),
              ),
              if (lastLabel != null) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: _StatTile(
                    icon: Icons.history,
                    label: S.t(lang, 'lastDhikrLabel'),
                    value: lastLabel,
                  ),
                ),
              ],
            ],
          ),
          if (mostPulled != null) ...[
            const SizedBox(height: 10),
            _StatTile(
              icon: Icons.emoji_events,
              label: S.t(lang, 'mostPulledDhikrLabel'),
              value: '${labelFor(mostPulled.dhikr)} · ${mostPulled.total}',
            ),
          ],
          if (pendingQada > 0) ...[
            const SizedBox(height: 10),
            InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const PrayerTrackerScreen()),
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
          if (topDhikrs.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                S.t(lang, 'noDhikrYetLabel'),
                style: TextStyle(color: AppTheme.charcoalNavy.withAlpha(170)),
              ),
            )
          else ...[
            Text(
              S.t(lang, 'topDhikrsSection'),
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppTheme.charcoalNavy.withAlpha(190),
                  ),
            ),
            const SizedBox(height: 6),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (var i = 0; i < topDhikrs.length; i++) ...[
                    if (i > 0) const Divider(height: 1),
                    ListTile(
                      dense: true,
                      leading: const CircleAvatar(
                        radius: 16,
                        backgroundColor: AppTheme.goldTint,
                        child: Icon(Icons.auto_awesome, size: 16, color: AppTheme.navy),
                      ),
                      title: Text(labelFor(topDhikrs[i].dhikr)),
                      trailing: Text(
                        '${topDhikrs[i].total}',
                        style: const TextStyle(fontWeight: FontWeight.w700, color: AppTheme.navy),
                      ),
                    ),
                  ],
                ],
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
          for (var i = 0; i < ayahVerses.length; i++) ...[
            if (i > 0) ...[
              const SizedBox(height: 8),
              Divider(height: 1, color: AppTheme.navy.withAlpha(30)),
              const SizedBox(height: 8),
            ],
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
        ],
      ),
    );
  }
}
