import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../data/dhikr_topics.dart';
import '../l10n/app_language.dart';
import '../l10n/content_translations.dart';
import '../l10n/strings.dart';
import '../models/dhikr_topic.dart';
import '../models/divine_name.dart';
import '../state/locale_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/topic_filter_bar.dart';
import '../widgets/topic_tag_chips.dart';
import 'counter_screen.dart';

/// Shows the 99 Names of Allah (Al-Asma al-Husna) with their Arabic script,
/// transliteration, meaning, and their classical Abjad (ebced) value. The
/// speaker icon next to a name reads its meaning and short explanation
/// aloud; tapping the rest of the card opens the counter so the user can
/// recite that name as many times as its Abjad value — the counter screen
/// shows the fuller explanation below the meaning.
class NamesScreen extends ConsumerStatefulWidget {
  const NamesScreen({super.key});

  @override
  ConsumerState<NamesScreen> createState() => _NamesScreenState();
}

/// Fixed per-row height the infinite wheel uses (ListWheelScrollView
/// requires a constant item extent).
const double _wheelItemExtent = 126;

class _NamesScreenState extends ConsumerState<NamesScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  DhikrTopic? _selectedTopic;

  late final FlutterTts _tts;
  int? _speakingNumber;

  @override
  void initState() {
    super.initState();
    _tts = FlutterTts();
    _tts.setLanguage('en-US');
    _tts.setSpeechRate(0.46);
    _tts.setCompletionHandler(() {
      if (mounted) setState(() => _speakingNumber = null);
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _tts.stop();
    super.dispose();
  }

  /// The locale code the on-device TTS engine should speak in for each
  /// app language (best-effort — falls back to the device's own default
  /// if that locale/voice isn't installed).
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
    }
  }

  Future<void> _speak(DivineName name) async {
    final lang = ref.read(languageProvider);
    if (_speakingNumber == name.number) {
      await _tts.stop();
      setState(() => _speakingNumber = null);
      return;
    }
    await _tts.stop();
    setState(() => _speakingNumber = name.number);
    await _tts.setLanguage(_ttsLocaleFor(lang));
    final translit = ContentTranslations.nameTransliteration(name, lang);
    final meaning = ContentTranslations.nameMeaning(name, lang);
    final description = ContentTranslations.nameDescription(name, lang);
    final intention =
        S.t(lang, 'intentionLabel', {'text': ContentTranslations.nameIntention(name, lang)});
    final spoken = [
      if (translit.isNotEmpty) translit,
      meaning,
      description,
      intention,
    ].join('. ');
    await _tts.speak(spoken);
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

  bool get _filtering => _query.trim().isNotEmpty || _selectedTopic != null;

  @override
  Widget build(BuildContext context) {
    final results = _filtered;
    final lang = ref.watch(languageProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(S.t(lang, 'namesOfAllahTitle')),
      ),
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
            child: _filtering
                ? (results.isEmpty
                    ? Center(child: Text(S.t(lang, 'noMatchingName')))
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        itemCount: results.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final name = results[index];
                          return _NameCard(
                            name: name,
                            isSpeaking: _speakingNumber == name.number,
                            onSpeak: () => _speak(name),
                            lang: lang,
                          );
                        },
                      ))
                // No search active: a genuinely infinite, looping vertical
                // wheel through all 99 Names — scroll past As-Sabur and it
                // simply continues from Allah again, in either direction.
                // The name nearest the centre magnifies into focus, like a
                // picker settling on a choice.
                : ListWheelScrollView.useDelegate(
                    itemExtent: _wheelItemExtent,
                    diameterRatio: 6,
                    perspective: 0.0012,
                    useMagnifier: true,
                    magnification: 1.14,
                    overAndUnderCenterOpacity: 0.55,
                    physics: const FixedExtentScrollPhysics(),
                    childDelegate: ListWheelChildLoopingListDelegate(
                      children: [
                        for (final name in divineNames)
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                              child: _NameCard(
                                name: name,
                                isSpeaking: _speakingNumber == name.number,
                                onSpeak: () => _speak(name),
                                height: _wheelItemExtent - 12,
                                lang: lang,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _NameCard extends StatelessWidget {
  final DivineName name;
  final bool isSpeaking;
  final VoidCallback onSpeak;
  final AppLanguage lang;

  /// Fixed height for use inside the infinite wheel (where every row must
  /// be the same height); left null for the natural, wrap-content size
  /// used in search results.
  final double? height;

  const _NameCard({
    required this.name,
    required this.isSpeaking,
    required this.onSpeak,
    required this.lang,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final nameColor = isDark ? Colors.white : AppTheme.charcoalNavy;
    final arabicColor = isDark ? AppTheme.gold : AppTheme.navy;
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: isDark ? Colors.white24 : AppTheme.navy.withAlpha(18)),
        boxShadow: [
          BoxShadow(
            color: AppTheme.charcoalNavy.withAlpha(14),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => CounterScreen(dhikr: name.toDhikr())),
          );
        },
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
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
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
                        if (height == null)
                          TopicTagChips(
                            topics: topicsFor('esma_${name.number}'),
                            lang: lang,
                            maxTags: 2,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              Material(
                color: isSpeaking ? AppTheme.gold.withAlpha(50) : Colors.transparent,
                shape: const CircleBorder(),
                child: IconButton(
                  tooltip: S.t(lang, 'readMeaningAloud'),
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    isSpeaking ? Icons.volume_up : Icons.volume_up_outlined,
                    size: 20,
                    color: isSpeaking
                        ? (isDark ? AppTheme.gold : AppTheme.navy)
                        : scheme.onSurfaceVariant,
                  ),
                  onPressed: onSpeak,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
