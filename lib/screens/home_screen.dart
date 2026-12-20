import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/dhikr_repository.dart';
import '../data/dhikr_topics.dart';
import '../l10n/app_language.dart';
import '../l10n/content_translations.dart';
import '../l10n/strings.dart';
import '../models/dhikr.dart';
import '../models/dhikr_topic.dart';
import '../models/divine_name.dart';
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
import 'prayer_tracker_screen.dart';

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
          _HomeSummaryBar(dhikrs: dhikrs, repo: repo, lang: lang),
          const _ZikirAyahCard(),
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

/// Compact summary row shown just under the search field: today's combined
/// dhikr count across every dhikr/Name, which one was pulled most recently,
/// and — only when one exists — a tappable reminder for a missed (kaza)
/// obligatory prayer, linking straight to the prayer tracker.
class _HomeSummaryBar extends ConsumerWidget {
  final List<Dhikr> dhikrs;
  final DhikrRepository repo;
  final AppLanguage lang;

  const _HomeSummaryBar({required this.dhikrs, required this.repo, required this.lang});

  String? _lastDhikrLabel() {
    final lastId = repo.lastActiveDhikrId;
    if (lastId == null) return null;
    final all = [...dhikrs, ...divineNames.map((n) => n.toDhikr())];
    for (final d in all) {
      if (d.id == lastId) {
        final label = ContentTranslations.dhikrTransliteration(d, lang);
        return label.isEmpty ? d.transliteration : label;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pendingQada = ref.watch(pendingQadaCountProvider);
    final lastLabel = _lastDhikrLabel();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _SummaryStat(
                  icon: Icons.auto_awesome,
                  label: S.t(lang, 'todayDhikrTotalLabel'),
                  value: '${repo.todayTotalAll}',
                ),
              ),
              if (lastLabel != null) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: _SummaryStat(
                    icon: Icons.history,
                    label: S.t(lang, 'lastDhikrLabel'),
                    value: lastLabel,
                  ),
                ),
              ],
            ],
          ),
          if (pendingQada > 0) ...[
            const SizedBox(height: 8),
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
        ],
      ),
    );
  }
}

class _SummaryStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _SummaryStat({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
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

/// A short, fixed set of verses on the virtue of dhikr, shown once on the
/// Home screen as a quiet reminder of why the list below it exists. Kept
/// in Turkish only (as given) rather than run through the 6-locale l10n
/// system — it's devotional text the user asked to be placed verbatim,
/// not interface copy.
class _ZikirAyahCard extends StatelessWidget {
  const _ZikirAyahCard();

  static const _verses = [
    ("İman edenlerin kalpleri ancak Allah'ın zikriyle mutmain olur.", 'Ra\'d, 28'),
    ('Beni zikrediniz, anınız ki ben de sizi anayım. Bana şükredin ve küfre sapmayın.', 'Bakara, 152'),
    (
      'Allah\'ı nefsinde, içinde huşû ve korku ile an, gece gündüz açık gizli onu zikret...',
      'A\'râf, 205',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppTheme.goldTint,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < _verses.length; i++) ...[
              if (i > 0) ...[
                const SizedBox(height: 8),
                Divider(height: 1, color: AppTheme.navy.withAlpha(30)),
                const SizedBox(height: 8),
              ],
              Text(
                '"${_verses[i].$1}"',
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
                  '— ${_verses[i].$2}',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppTheme.ochre,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            ],
          ],
        ),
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
