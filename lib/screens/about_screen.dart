import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/strings.dart';
import '../state/locale_provider.dart';
import '../widgets/app_logo.dart';
import '../widgets/legal_links_card.dart';
import '../widgets/ltr_app_bar.dart';

/// A short "About this app" screen: name, purpose, and version.
class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    return Scaffold(
      appBar: LtrAppBar(AppBar(title: Text(S.t(lang, 'aboutApp')))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Center(child: AppLogo(size: 84)),
          const SizedBox(height: 16),
          Center(
            child: Text(
              S.t(lang, 'appTitle'),
              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 4),
          Center(
            child: Text(
              S.t(lang, 'versionLabel', {'v': '1.0.0'}),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          const SizedBox(height: 24),
          // Centered, like the logo/title/version above it -- left-aligned
          // (the default) made this ragged-right paragraph look lopsided,
          // hugging the left edge with growing whitespace on the right on
          // its shorter lines, even though the ListView's padding is the
          // same 20 on both sides.
          Text(
            S.t(lang, 'aboutAppBody'),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.menu_book_outlined),
                  title: Text(S.t(lang, 'aboutFeatureDhikr')),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.auto_awesome_outlined),
                  title: Text(S.t(lang, 'aboutFeatureNames')),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.front_hand_outlined),
                  title: Text(S.t(lang, 'aboutFeatureDuas')),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.star_rounded),
                  title: Text(S.t(lang, 'aboutFeatureFavorites')),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.military_tech_outlined),
                  title: Text(S.t(lang, 'aboutFeatureBadges')),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.schedule),
                  title: Text(S.t(lang, 'aboutFeaturePrayerTimes')),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.calendar_month_outlined),
                  title: Text(S.t(lang, 'aboutFeaturePrayer')),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.groups_rounded),
                  title: Text(S.t(lang, 'aboutFeatureFriends')),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.auto_awesome_mosaic_rounded),
                  title: Text(S.t(lang, 'aboutFeatureBeads')),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.notifications_active_rounded),
                  title: Text(S.t(lang, 'aboutFeatureReminders')),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.cloud_sync_outlined),
                  title: Text(S.t(lang, 'aboutFeatureBackup')),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          LegalLinksCard(lang: lang),
          const SizedBox(height: 24),
          Center(
            child: Text(
              S.t(lang, 'madeWith'),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
