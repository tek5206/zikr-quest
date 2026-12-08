import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/dhikr_repository.dart';
import '../l10n/app_language.dart';
import '../l10n/content_translations.dart';
import '../l10n/strings.dart';
import '../models/dhikr.dart';
import '../state/auth_providers.dart';
import '../state/locale_provider.dart';
import '../state/providers.dart';
import '../widgets/language_menu_button.dart';
import 'counter_screen.dart';

/// Dhikr selection screen: the user taps a dhikr to move to its counter.
/// v1: simple list. Will move to a card/grid layout during UI polish.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dhikrs = ref.watch(dhikrListProvider);
    final streak = ref.watch(streakProvider);
    final repo = ref.watch(dhikrRepositoryProvider);
    final lang = ref.watch(languageProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(S.t(lang, 'appTitle')),
        actions: [
          const LanguageMenuButton(),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text('${streak.current}'),
            ),
          ),
          IconButton(
            tooltip: S.t(lang, 'logout'),
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authRepositoryProvider).signOut(),
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: dhikrs.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final dhikr = dhikrs[index];
          final total = repo.totalFor(dhikr.id);
          final today = repo.todayFor(dhikr.id);
          return _DhikrCard(dhikr: dhikr, total: total, today: today, lang: lang);
        },
      ),
    );
  }
}

class _DhikrCard extends StatelessWidget {
  final Dhikr dhikr;
  final int total;
  final int today;
  final AppLanguage lang;

  const _DhikrCard({
    required this.dhikr,
    required this.total,
    required this.today,
    required this.lang,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        title: Text(
          ContentTranslations.dhikrTransliteration(dhikr, lang).isEmpty
              ? dhikr.arabic
              : ContentTranslations.dhikrTransliteration(dhikr, lang),
          style: Theme.of(context).textTheme.titleMedium,
          textDirection:
              ContentTranslations.dhikrTransliteration(dhikr, lang).isEmpty
                  ? TextDirection.rtl
                  : TextDirection.ltr,
        ),
        subtitle: Text(ContentTranslations.dhikrMeaning(dhikr, lang)),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text('${S.t(lang, 'today')}: $today'),
            Text(
              '${S.t(lang, 'total')}: $total',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => CounterScreen(dhikr: dhikr)),
          );
        },
      ),
    );
  }
}
