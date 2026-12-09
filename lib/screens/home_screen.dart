import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/dhikr_repository.dart';
import '../data/dhikr_topics.dart';
import '../l10n/app_language.dart';
import '../l10n/content_translations.dart';
import '../l10n/strings.dart';
import '../models/dhikr.dart';
import '../models/dhikr_topic.dart';
import '../state/auth_providers.dart';
import '../state/locale_provider.dart';
import '../state/providers.dart';
import '../widgets/topic_filter_bar.dart';
import '../widgets/topic_tag_chips.dart';
import 'counter_screen.dart';

/// Dhikr selection screen: the user taps a dhikr to move to its counter.
/// Has a search field and a "Ne için?" topic filter bar, like the 99 Names
/// screen.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  DhikrTopic? _selectedTopic;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Dhikr> _filter(List<Dhikr> dhikrs, AppLanguage lang) {
    var results = dhikrs;
    if (_selectedTopic != null) {
      final topic = _selectedTopic;
      results = results.where((d) => topicsFor(d.id).contains(topic)).toList();
    }
    final q = _query.trim().toLowerCase();
    if (q.isNotEmpty) {
      results = results.where((d) {
        return d.transliteration.toLowerCase().contains(q) ||
            ContentTranslations.dhikrTransliteration(d, lang).toLowerCase().contains(q) ||
            ContentTranslations.dhikrMeaning(d, lang).toLowerCase().contains(q) ||
            d.arabic.contains(q);
      }).toList();
    }
    return results;
  }

  @override
  Widget build(BuildContext context) {
    final dhikrs = ref.watch(dhikrListProvider);
    final streak = ref.watch(streakProvider);
    final repo = ref.watch(dhikrRepositoryProvider);
    final lang = ref.watch(languageProvider);
    final results = _filter(dhikrs, lang);

    return Scaffold(
      appBar: AppBar(
        title: Text(S.t(lang, 'appTitle')),
        actions: [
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
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: S.t(lang, 'searchDhikrHint'),
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => setState(() {
                          _searchCtrl.clear();
                          _query = '';
                        }),
                      ),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                isDense: true,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 16, bottom: 6),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                S.t(lang, 'whatFor').toUpperCase(),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      letterSpacing: 0.6,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
            ),
          ),
          TopicFilterBar(
            selected: _selectedTopic,
            onChanged: (t) => setState(() => _selectedTopic = t),
            lang: lang,
          ),
          const SizedBox(height: 8),
          Expanded(
            child: results.isEmpty
                ? Center(child: Text(S.t(lang, 'noMatchingName')))
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    itemCount: results.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final dhikr = results[index];
                      final total = repo.totalFor(dhikr.id);
                      final today = repo.todayFor(dhikr.id);
                      return _DhikrCard(dhikr: dhikr, total: total, today: today, lang: lang);
                    },
                  ),
          ),
        ],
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
    final topics = topicsFor(dhikr.id);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => CounterScreen(dhikr: dhikr)),
          );
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ContentTranslations.dhikrTransliteration(dhikr, lang).isEmpty
                          ? dhikr.arabic
                          : ContentTranslations.dhikrTransliteration(dhikr, lang),
                      style: Theme.of(context).textTheme.titleMedium,
                      textDirection:
                          ContentTranslations.dhikrTransliteration(dhikr, lang).isEmpty
                              ? TextDirection.rtl
                              : TextDirection.ltr,
                    ),
                    const SizedBox(height: 2),
                    Text(ContentTranslations.dhikrMeaning(dhikr, lang)),
                    if (topics.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      TopicTagChips(topics: topics, lang: lang),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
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
            ],
          ),
        ),
      ),
    );
  }
}
