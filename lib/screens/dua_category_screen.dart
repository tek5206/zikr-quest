import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../data/dhikr_topics.dart';
import '../l10n/app_language.dart';
import '../l10n/dua_translations.dart';
import '../l10n/strings.dart';
import '../models/dhikr_topic.dart';
import '../models/dua.dart';
import '../state/favorites_provider.dart';
import '../state/locale_provider.dart';
import '../widgets/ltr_app_bar.dart';
import '../widgets/topic_filter_bar.dart';
import '../widgets/topic_tag_chips.dart';

/// Lists the duas in one category, with their Arabic text, transliteration,
/// meaning, and source (which verse, hadith collection, or prophet it comes
/// from). The speaker icon reads the meaning and source aloud.
class DuaCategoryScreen extends ConsumerStatefulWidget {
  final DuaCategory category;
  const DuaCategoryScreen({super.key, required this.category});

  @override
  ConsumerState<DuaCategoryScreen> createState() => _DuaCategoryScreenState();
}

class _DuaCategoryScreenState extends ConsumerState<DuaCategoryScreen> {
  late final FlutterTts _tts;
  String? _speakingId;

  final _searchCtrl = TextEditingController();
  String _query = '';
  DhikrTopic? _selectedTopic;

  @override
  void initState() {
    super.initState();
    _tts = FlutterTts();
    _tts.setLanguage('en-US');
    _tts.setSpeechRate(0.46);
    _tts.setCompletionHandler(() {
      if (mounted) setState(() => _speakingId = null);
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _tts.stop();
    super.dispose();
  }

  List<Dua> _filtered(AppLanguage lang) {
    var results = duasFor(widget.category);
    if (_selectedTopic != null) {
      final topic = _selectedTopic;
      results = results.where((d) => topicsFor(d.id).contains(topic)).toList();
    }
    final q = _query.trim().toLowerCase();
    if (q.isNotEmpty) {
      results = results.where((d) {
        return d.transliteration.toLowerCase().contains(q) ||
            d.meaning.toLowerCase().contains(q) ||
            DuaTranslations.meaning(d, lang).toLowerCase().contains(q) ||
            d.source.toLowerCase().contains(q) ||
            DuaTranslations.source(d, lang).toLowerCase().contains(q);
      }).toList();
    }
    return results;
  }

  static String _ttsLocaleFor(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.tr:
        return 'tr-TR';
      case AppLanguage.ar:
        return 'ar-SA';
      case AppLanguage.es:
        return 'es-ES';
      case AppLanguage.bn:
        return 'bn-BD';
      case AppLanguage.hi:
        return 'hi-IN';
      case AppLanguage.en:
        return 'en-US';
      case AppLanguage.de:
        return 'de-DE';
    }
  }

  Future<void> _speak(Dua dua) async {
    if (_speakingId == dua.id) {
      await _tts.stop();
      setState(() => _speakingId = null);
      return;
    }
    await _tts.stop();
    setState(() => _speakingId = dua.id);
    final lang = ref.read(languageProvider);
    await _tts.setLanguage(_ttsLocaleFor(lang));
    // Only the translation is read aloud — not the transliteration, source
    // citation, or note, which would make the audio needlessly long.
    await _tts.speak(DuaTranslations.meaning(dua, lang));
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final items = _filtered(lang);
    return Scaffold(
      appBar: LtrAppBar(AppBar(
        title: Text(widget.category.localizedLabel(lang)),
      )),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: S.t(lang, 'searchDuaHint'),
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
            child: items.isEmpty
                ? Center(child: Text(S.t(lang, 'noMatchingDua')))
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) => _DuaCard(
                      dua: items[index],
                      isSpeaking: _speakingId == items[index].id,
                      onSpeak: () => _speak(items[index]),
                      lang: lang,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _DuaCard extends ConsumerStatefulWidget {
  final Dua dua;
  final bool isSpeaking;
  final VoidCallback onSpeak;
  final AppLanguage lang;

  const _DuaCard({
    required this.dua,
    required this.isSpeaking,
    required this.onSpeak,
    required this.lang,
  });

  @override
  ConsumerState<_DuaCard> createState() => _DuaCardState();
}

class _DuaCardState extends ConsumerState<_DuaCard> {
  bool _noteExpanded = false;

  @override
  Widget build(BuildContext context) {
    final dua = widget.dua;
    final lang = widget.lang;
    final scheme = Theme.of(context).colorScheme;
    final note = DuaTranslations.note(dua, lang);
    final isFavorite = ref.watch(favoritesProvider).contains(dua.id);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Material(
                  color: widget.isSpeaking ? scheme.primaryContainer : Colors.transparent,
                  shape: const CircleBorder(),
                  child: IconButton(
                    tooltip: S.t(lang, 'readAloud'),
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                    icon: Icon(
                      widget.isSpeaking ? Icons.volume_up : Icons.volume_up_outlined,
                      size: 18,
                      color: widget.isSpeaking ? scheme.primary : scheme.onSurfaceVariant,
                    ),
                    onPressed: widget.onSpeak,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    dua.arabic,
                    textAlign: TextAlign.right,
                    textDirection: TextDirection.rtl,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          height: 1.6,
                        ),
                  ),
                ),
                Material(
                  color: Colors.transparent,
                  shape: const CircleBorder(),
                  child: IconButton(
                    tooltip: S.t(lang, isFavorite ? 'removeFromFavorites' : 'addToFavorites'),
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                    icon: Icon(
                      isFavorite ? Icons.star : Icons.star_border,
                      size: 20,
                      color: isFavorite ? scheme.primary : scheme.onSurfaceVariant,
                    ),
                    onPressed: () => ref.read(favoritesProvider.notifier).toggle(dua.id),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              dua.transliteration,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontStyle: FontStyle.italic,
                  ),
            ),
            const SizedBox(height: 6),
            Text(DuaTranslations.meaning(dua, lang), style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 8),
            TopicTagChips(topics: topicsFor(dua.id), lang: lang, maxTags: 3),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.menu_book_outlined, size: 14, color: scheme.primary),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    DuaTranslations.source(dua, lang),
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              ],
            ),
            if (note != null) ...[
              const SizedBox(height: 6),
              InkWell(
                onTap: () => setState(() => _noteExpanded = !_noteExpanded),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      S.t(lang, 'whatIsItFor'),
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    Icon(
                      _noteExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                      size: 18,
                      color: scheme.primary,
                    ),
                  ],
                ),
              ),
              AnimatedCrossFade(
                duration: const Duration(milliseconds: 180),
                crossFadeState:
                    _noteExpanded ? CrossFadeState.showFirst : CrossFadeState.showSecond,
                firstChild: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    note,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                  ),
                ),
                secondChild: const SizedBox.shrink(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
