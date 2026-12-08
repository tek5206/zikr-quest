import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../l10n/app_language.dart';
import '../l10n/badge_translations.dart';
import '../l10n/content_translations.dart';
import '../l10n/strings.dart';
import '../models/app_badge.dart';
import '../models/dhikr.dart';
import '../state/locale_provider.dart';
import '../state/profile_providers.dart';
import '../state/providers.dart';
import '../theme/app_theme.dart';
import '../widgets/language_menu_button.dart';
import '../widgets/progress_ring.dart';

/// Background gradient shown behind the counter — the same brand navy
/// gradient for every dhikr, for a single, consistent, professional look.
List<Color> _backgroundGradientFor(String dhikrId) {
  return const [AppTheme.navy, AppTheme.charcoalNavy];
}

/// Irregular 99-Names transliterations whose vocative ("Ya ...") form isn't
/// just stripping a leading article — written out by hand for these few.
const Map<String, String> _vocativeOverridesEn = {
  'Allah': 'Ya Allah',
  'Malik-ul-Mulk': 'Ya Malikal-Mulk',
  'Dhu-l-Jalali wa-l-Ikram': 'Ya Dhal-Jalali wal-Ikram',
};

/// Same irregular overrides, for the Turkish ("Esmâ-i Hüsnâ") spelling.
const Map<String, String> _vocativeOverridesTr = {
  'Allah': 'Yâ Allah',
  "Mâlikü'l-Mülk": 'Yâ Mâlikel-Mülk',
  "Zü'l-Celâli ve'l-İkrâm": 'Yâ Zelcelâli vel İkrâm',
};

/// Strips a leading Arabic definite-article transliteration (Al-, Ar-,
/// As-, Ash-, An-, Az-, ... in English/Spanish/Bengali/Hindi romanization,
/// El-, Er-, Eş-, Ez-, Es-, Ed-, En- in Turkish) and prepends "Ya "/"Yâ " —
/// turning e.g. "Al-Malik" into "Ya Malik", the traditional vocative form
/// used while reciting a Name of Allah.
String _vocativeFor(String transliteration, AppLanguage lang) {
  if (lang == AppLanguage.tr) {
    final override = _vocativeOverridesTr[transliteration];
    if (override != null) return override;
    final match = RegExp(r'^(Eş|Ez|Es|Ed|En|El|Er)-').firstMatch(transliteration);
    if (match != null) return 'Yâ ${transliteration.substring(match.end)}';
    return 'Yâ $transliteration';
  }
  final override = _vocativeOverridesEn[transliteration];
  if (override != null) return override;
  final match = RegExp(r'^(Ash|Adh|Ath|Adz|Al|Ar|As|An|Az)-').firstMatch(transliteration);
  if (match != null) {
    return 'Ya ${transliteration.substring(match.end)}';
  }
  return 'Ya $transliteration';
}

/// The large call-out shown right above the counter ring — the actual
/// words to say on each tap: the vocative ("Ya Malik") for a Name of
/// Allah, or the dhikr's own transliteration for everything else. Empty
/// for Arabic, since the Arabic script shown elsewhere already serves
/// this purpose there.
String _tapLabelFor(Dhikr dhikr, AppLanguage lang) {
  final translit = ContentTranslations.dhikrTransliteration(dhikr, lang);
  if (translit.isEmpty) return '';
  if (dhikr.id.startsWith('esma_')) return _vocativeFor(translit, lang);
  return translit;
}

/// Counter screen: tap, choose a target, simple completion feedback.
class CounterScreen extends ConsumerStatefulWidget {
  final Dhikr dhikr;
  const CounterScreen({super.key, required this.dhikr});

  @override
  ConsumerState<CounterScreen> createState() => _CounterScreenState();
}

class _CounterScreenState extends ConsumerState<CounterScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bumpController;
  late final FlutterTts _arabicTts;
  bool _speakingArabic = false;

  @override
  void initState() {
    super.initState();
    _bumpController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
      lowerBound: 0.9,
      upperBound: 1.0,
      value: 1.0,
    );
    _arabicTts = FlutterTts();
    _arabicTts.setLanguage('ar-SA');
    _arabicTts.setSpeechRate(0.38);
    _arabicTts.setCompletionHandler(() {
      if (mounted) setState(() => _speakingArabic = false);
    });
  }

  @override
  void dispose() {
    _bumpController.dispose();
    _arabicTts.stop();
    super.dispose();
  }

  Future<void> _speakArabic(String arabic) async {
    if (_speakingArabic) {
      await _arabicTts.stop();
      setState(() => _speakingArabic = false);
      return;
    }
    await _arabicTts.stop();
    setState(() => _speakingArabic = true);
    await _arabicTts.speak(arabic);
  }

  Future<void> _onTap(CounterNotifier notifier, CounterState state) async {
    if (state.isComplete) return;
    HapticFeedback.lightImpact();
    _bumpController.reverse().then((_) => _bumpController.forward());
    await notifier.tap();
    final newBadges = await checkAndAwardBadges(ref);
    if (newBadges.isNotEmpty && mounted) {
      for (final badge in newBadges) {
        _showBadgeEarnedSnack(badge);
      }
    }
  }

  void _showBadgeEarnedSnack(AppBadge badge) {
    final lang = ref.read(languageProvider);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
        content: Row(
          children: [
            Image.asset(
              badge.iconAsset,
              width: 24,
              height: 24,
              color: Colors.white,
              colorBlendMode: BlendMode.srcIn,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(S.t(lang, 'newBadgeEarned', {
                'title': BadgeTranslations.title(badge, lang),
                'description': BadgeTranslations.description(badge, lang),
              })),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showEditCountDialog(
    BuildContext context,
    CounterNotifier notifier,
    CounterState state,
  ) async {
    final lang = ref.read(languageProvider);
    final controller = TextEditingController(text: '${state.count}');
    final newValue = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(S.t(lang, 'editCount')),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: S.t(lang, 'currentCount'),
            helperText: S.t(lang, 'editCountHelper'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(S.t(lang, 'cancel')),
          ),
          FilledButton(
            onPressed: () {
              final parsed = int.tryParse(controller.text.trim());
              Navigator.of(ctx).pop(parsed);
            },
            child: Text(S.t(lang, 'save')),
          ),
        ],
      ),
    );
    if (newValue != null) {
      await notifier.setCount(newValue);
    }
  }

  void _showCompletionSheet(BuildContext context, CounterState state) {
    HapticFeedback.heavyImpact();
    final lang = ref.read(languageProvider);
    showModalBottomSheet(
      context: context,
      isDismissible: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.auto_awesome, size: 56, color: AppTheme.gold),
            const SizedBox(height: 12),
            Text(
              S.t(lang, 'completed'),
              style: Theme.of(ctx).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              S.t(lang, 'recitedTimes', {
                'name': ContentTranslations.dhikrTransliteration(state.dhikr, lang),
                'target': '${state.target}',
              }),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(S.t(lang, 'continueLabel')),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dhikr = widget.dhikr;
    final state = ref.watch(counterProvider(dhikr));
    final notifier = ref.read(counterProvider(dhikr).notifier);
    final lang = ref.watch(languageProvider);

    ref.listen(counterProvider(dhikr), (prev, next) {
      if (next.justCompleted) {
        _showCompletionSheet(context, next);
        notifier.acknowledgeCompletion();
      }
    });

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          ContentTranslations.dhikrTransliteration(dhikr, lang).isEmpty
              ? dhikr.arabic
              : ContentTranslations.dhikrTransliteration(dhikr, lang),
          style: const TextStyle(color: Colors.white),
        ),
        actions: [
          const LanguageMenuButton(iconColor: Colors.white),
          IconButton(
            tooltip: S.t(lang, 'editCount'),
            onPressed: () => _showEditCountDialog(context, notifier, state),
            icon: const Icon(Icons.edit_outlined, color: Colors.white),
          ),
          // A Name of Allah has one fixed target (its own Abjad value) —
          // nothing to choose, so the target-picker is only shown when
          // there is actually more than one preset to pick from.
          if (dhikr.targetPresets.length > 1)
            PopupMenuButton<int>(
              tooltip: S.t(lang, 'chooseTarget'),
              onSelected: notifier.changeTarget,
              itemBuilder: (_) => dhikr.targetPresets
                  .map((t) => PopupMenuItem(
                      value: t, child: Text(S.t(lang, 'reps', {'n': '$t'}))))
                  .toList(),
              icon: const Icon(Icons.flag_outlined, color: Colors.white),
            ),
        ],
      ),
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: _backgroundGradientFor(dhikr.id),
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 56),
              Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      dhikr.arabic,
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: Colors.white,
                            shadows: const [
                              Shadow(blurRadius: 12, color: Colors.black54),
                            ],
                          ),
                      textDirection: TextDirection.rtl,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Material(
                    color: _speakingArabic
                        ? Colors.white.withAlpha(60)
                        : Colors.transparent,
                    shape: const CircleBorder(),
                    child: IconButton(
                      tooltip: S.t(lang, 'listenInArabic'),
                      onPressed: () => _speakArabic(dhikr.arabic),
                      icon: Icon(
                        _speakingArabic ? Icons.volume_up : Icons.volume_up_outlined,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  ContentTranslations.dhikrMeaning(dhikr, lang),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withAlpha(230),
                        shadows: const [
                          Shadow(blurRadius: 8, color: Colors.black45),
                        ],
                      ),
                  textAlign: TextAlign.center,
                ),
              ),
              if (ContentTranslations.dhikrDescription(dhikr, lang) != null) ...[
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Text(
                    ContentTranslations.dhikrDescription(dhikr, lang)!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.white.withAlpha(190),
                          shadows: const [
                            Shadow(blurRadius: 6, color: Colors.black45),
                          ],
                        ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
              if (ContentTranslations.dhikrIntention(dhikr, lang) != null) ...[
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Text(
                    S.t(lang, 'intentionLabel', {'text': ContentTranslations.dhikrIntention(dhikr, lang)!}),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.white.withAlpha(190),
                          fontStyle: FontStyle.italic,
                          shadows: const [
                            Shadow(blurRadius: 6, color: Colors.black45),
                          ],
                        ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
              const Spacer(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  _tapLabelFor(dhikr, lang),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: AppTheme.gold,
                        fontWeight: FontWeight.w700,
                        shadows: const [
                          Shadow(blurRadius: 10, color: Colors.black54),
                        ],
                      ),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                flex: 6,
                child: Center(
                  child: GestureDetector(
                    onTap: () => _onTap(notifier, state),
                    child: ScaleTransition(
                      scale: _bumpController,
                      child: ProgressRing(
                        progress: state.progress,
                        count: state.count,
                        target: state.target,
                        trackColorOverride: Colors.white.withAlpha(40),
                        progressColorOverride: AppTheme.gold,
                        textColorOverride: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 32, top: 8),
                child: Text(
                  state.isComplete
                      ? S.t(lang, 'goalReached')
                      : S.t(lang, 'tapToContinue'),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withAlpha(220),
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
