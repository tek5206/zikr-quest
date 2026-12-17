import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/strings.dart';
import '../state/locale_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/legal_links_card.dart';

/// A short "About this app" screen: name, purpose, and version.
class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    return Scaffold(
      appBar: AppBar(title: Text(S.t(lang, 'aboutApp'))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Container(
              width: 76,
              height: 76,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppTheme.navy, AppTheme.charcoalNavy],
                ),
              ),
              alignment: Alignment.center,
              child: const Icon(Icons.auto_awesome, color: AppTheme.gold, size: 36),
            ),
          ),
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
          Text(S.t(lang, 'aboutAppBody'), style: Theme.of(context).textTheme.bodyMedium),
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
                  leading: const Icon(Icons.military_tech_outlined),
                  title: Text(S.t(lang, 'aboutFeatureBadges')),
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
