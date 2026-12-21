import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/dhikr_topics.dart';
import '../l10n/app_language.dart';
import '../l10n/content_translations.dart';
import '../l10n/strings.dart';
import '../models/dhikr_topic.dart';
import '../models/divine_name.dart';
import '../state/locale_provider.dart';
import '../state/providers.dart';
import '../theme/app_theme.dart';
import '../widgets/ltr_app_bar.dart';
import '../widgets/menu_button.dart';
import '../widgets/pressable_scale.dart';
import '../widgets/topic_filter_bar.dart';
import 'counter_screen.dart';

/// This tab's own index in MainShell's bottom nav (see mainShellTabIndexProvider).
const int _kNamesTabIndex = 2;

/// Shows the 99 Names of Allah (Al-Asma al-Husna) with their Arabic script,
/// transliteration, meaning, and their classical Abjad (ebced) value.
/// Tapping a card opens the counter so the user can recite that name as
/// many times as its Abjad value — the counter screen shows the fuller
/// explanation below the meaning.
class NamesScreen extends ConsumerStatefulWidget {
  const NamesScreen({super.key});

  @override
  ConsumerState<NamesScreen> createState() => _NamesScreenState();
}

class _NamesScreenState extends ConsumerState<NamesScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  DhikrTopic? _selectedTopic;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<DivineName> get _filtered {
    final lang = ref.read(languageProvider);
    var results = divineNames;
    if (_selectedTopic != null) {
      final topic = _selectedTopic;
      results =
          results.where((n) => topicsFor('esma_${n.number}').contains(topic)).toList();
    }
    final q = _query.trim().toLowerCase();
    if (q.isNotEmpty) {
      results = results.where((n) {
        return n.transliteration.toLowerCase().contains(q) ||
            ContentTranslations.nameTransliteration(n, lang).toLowerCase().contains(q) ||
            n.meaning.toLowerCase().contains(q) ||
            ContentTranslations.nameMeaning(n, lang).toLowerCase().contains(q) ||
            n.description.toLowerCase().contains(q) ||
            n.intention.toLowerCase().contains(q) ||
            '${n.number}' == q;
      }).toList();
    }
    return results;
  }

  @override
  Widget build(BuildContext context) {
    // This tab stays mounted in MainShell's IndexedStack while another tab
    // shows, so switching tabs never disposes this State on its own — left
    // alone, the search text and topic filter would still be there the next
    // time this tab is shown. Reset the moment the user switches away.
    ref.listen<int>(mainShellTabIndexProvider, (previous, next) {
      if (previous == _kNamesTabIndex && next != _kNamesTabIndex) {
        setState(() {
          _searchCtrl.clear();
          _query = '';
          _selectedTopic = null;
        });
      }
    });
    final results = _filtered;
    final lang = ref.watch(languageProvider);
    return Scaffold(
      appBar: LtrAppBar(AppBar(
        leading: const MenuButton(),
        title: Text(S.t(lang, 'namesOfAllahTitle')),
      )),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: S.t(lang, 'searchNameHint'),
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
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                isDense: true,
              ),
            ),
          ),
          const SizedBox(height: 4),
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
            // A plain scrollable list for all 99 Names (filtered or not).
            // This used to be a 3D "wheel" (ListWheelScrollView) that
            // centered the selected item vertically — fine while it
            // looped infinitely, but once the loop was removed (so it
            // stops at Allah / As-Sabur) that centering left a large,
            // permanently empty gap above the first item and below the
            // last. A regular list has no such notion of a centered
            // "current" item, so there's no gap at either end.
            child: results.isEmpty
                ? Center(child: Text(S.t(lang, 'noMatchingName')))
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, AppTheme.navBarClearance),
                    itemCount: results.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final name = results[index];
                      return _NameCard(
                        name: name,
                        lang: lang,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _NameCard extends StatelessWidget {
  final DivineName name;
  final AppLanguage lang;

  const _NameCard({
    required this.name,
    required this.lang,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final nameColor = isDark ? Colors.white : AppTheme.charcoalNavy;
    final arabicColor = isDark ? AppTheme.gold : AppTheme.navy;
    final radius = BorderRadius.circular(18);
    return PressableScale(
      borderRadius: radius,
      // The animated press shadow below replaces this card's own static
      // one, so there's a single consistent "lift" effect instead of two
      // shadows stacking.
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => CounterScreen(dhikr: name.toDhikr())),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          // Same card-on-page formula as everywhere else: white on the
          // cream page background in light mode, navy on the near-black
          // page background in dark mode. (scheme.surface was equal to
          // the dark scaffold background itself, so these cards used to
          // be invisible there but for a faint border.)
          color: AppTheme.cardColor(context),
          borderRadius: radius,
          border: Border.all(color: isDark ? Colors.white24 : AppTheme.navy.withAlpha(18)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 10, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppTheme.navy, AppTheme.charcoalNavy],
                  ),
                ),
                child: Text(
                  '${name.number}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            ContentTranslations.nameTransliteration(name, lang),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: nameColor,
                                ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          name.arabic,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: arabicColor,
                              ),
                          textDirection: TextDirection.rtl,
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      ContentTranslations.nameMeaning(name, lang),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.gold.withAlpha(isDark ? 36 : 46),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.tag,
                            size: 12,
                            color: isDark ? AppTheme.gold : AppTheme.charcoalNavy,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '${S.t(lang, 'ebced')} ${name.abjadValue}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: isDark ? AppTheme.gold : AppTheme.charcoalNavy,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
