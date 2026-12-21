import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/dhikr_topics.dart';
import '../l10n/app_language.dart';
import '../l10n/content_translations.dart';
import '../l10n/strings.dart';
import '../models/dhikr.dart';
import '../models/dhikr_topic.dart';
import '../state/locale_provider.dart';
import '../state/profile_providers.dart';
import '../state/providers.dart';
import '../theme/app_theme.dart';
import '../widgets/ltr_app_bar.dart';
import '../widgets/pressable_scale.dart';
import '../widgets/menu_button.dart';
import '../widgets/topic_filter_bar.dart';
import 'counter_screen.dart';
import 'custom_dhikr_screen.dart';

/// This tab's own index in MainShell's bottom nav (see mainShellTabIndexProvider).
const int _kDhikrsTabIndex = 1;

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
    // This tab stays mounted in MainShell's IndexedStack while another tab
    // shows, so switching tabs never disposes this State on its own — left
    // alone, the search text and topic filter would still be there the next
    // time this tab is shown. Reset the moment the user switches away.
    ref.listen<int>(mainShellTabIndexProvider, (previous, next) {
      if (previous == _kDhikrsTabIndex && next != _kDhikrsTabIndex) {
        setState(() {
          _searchCtrl.clear();
          _query = '';
          _selectedTopic = null;
        });
      }
    });
    final dhikrs = ref.watch(dhikrListProvider);
    final repo = ref.watch(dhikrRepositoryProvider);
    final lang = ref.watch(languageProvider);
    final results = _filter(dhikrs, lang);
    final dhikrTargets =
        ref.watch(targetsProvider).asData?.value.dhikrTargets ?? const <String, int>{};

    return Scaffold(
      appBar: LtrAppBar(AppBar(
        leading: const MenuButton(),
        title: Text(S.t(lang, 'dhikrsTab')),
        actions: [
          IconButton(
            tooltip: S.t(lang, 'addCustomDhikr'),
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const CustomDhikrScreen()),
            ),
          ),
        ],
      )),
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
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, AppTheme.navBarClearance),
                    itemCount: results.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final dhikr = results[index];
                      final total = repo.totalFor(dhikr.id);
                      final today = repo.todayFor(dhikr.id);
                      final goalTarget = dhikrTargets[dhikr.id];
                      final isCustom = dhikr.id.startsWith('custom_');
                      return _DhikrCard(
                        dhikr: dhikr,
                        total: total,
                        today: today,
                        goalTarget: goalTarget,
                        lang: lang,
                        onDelete: isCustom
                            ? () async {
                                final confirmed = await showDialog<bool>(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: Text(S.t(lang, 'deleteCustomDhikr')),
                                    content: Text(S.t(lang, 'deleteCustomDhikrConfirmBody')),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.of(ctx).pop(false),
                                        child: Text(S.t(lang, 'cancel')),
                                      ),
                                      FilledButton(
                                        onPressed: () => Navigator.of(ctx).pop(true),
                                        child: Text(S.t(lang, 'deleteCustomDhikr')),
                                      ),
                                    ],
                                  ),
                                );
                                if (confirmed == true) {
                                  await ref
                                      .read(customDhikrsProvider.notifier)
                                      .delete(dhikr.id);
                                }
                              }
                            : null,
                      );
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
  final int? goalTarget;
  final AppLanguage lang;
  final VoidCallback? onDelete;

  const _DhikrCard({
    required this.dhikr,
    required this.total,
    required this.today,
    required this.lang,
    this.goalTarget,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(18);
    return PressableScale(
      borderRadius: radius,
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => CounterScreen(dhikr: dhikr)),
        );
      },
      child: Card(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: radius),
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            ContentTranslations.dhikrTransliteration(dhikr, lang).isEmpty
                                ? dhikr.arabic
                                : ContentTranslations.dhikrTransliteration(dhikr, lang),
                            style: Theme.of(context).textTheme.titleMedium,
                            textDirection:
                                ContentTranslations.dhikrTransliteration(dhikr, lang).isEmpty
                                    ? TextDirection.rtl
                                    : TextDirection.ltr,
                          ),
                        ),
                        if (onDelete != null) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppTheme.gold.withAlpha(41),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              S.t(lang, 'customDhikrBadge'),
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: AppTheme.gold,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),
                        ],
                      ],
                    ),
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
                  if (goalTarget != null && goalTarget! > 0) ...[
                    const SizedBox(height: 4),
                    SizedBox(
                      width: 56,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: (today / goalTarget!).clamp(0, 1).toDouble(),
                          minHeight: 5,
                          // In-progress uses the theme's default (gold);
                          // reached switches to the brand's sage green
                          // rather than a generic Material green, so it
                          // still reads as "this app", not an accident.
                          color: today >= goalTarget! ? AppTheme.sage : null,
                        ),
                      ),
                    ),
                  ],
                  if (onDelete != null)
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      icon: Icon(
                        Icons.delete_outline,
                        size: 18,
                        color: Theme.of(context).colorScheme.error,
                      ),
                      onPressed: onDelete,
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
