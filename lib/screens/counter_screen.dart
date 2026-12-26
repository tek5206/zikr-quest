import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_language.dart';
import '../l10n/badge_translations.dart';
import '../l10n/content_translations.dart';
import '../l10n/strings.dart';
import '../models/app_badge.dart';
import '../models/bead_skin.dart';
import '../models/dhikr.dart';
import '../models/divine_name.dart';
import '../services/analytics_service.dart';
import '../services/haptic_service.dart';
import '../services/sound_service.dart';
import '../state/bead_skin_provider.dart';
import '../state/favorites_provider.dart';
import '../state/locale_provider.dart';
import '../state/profile_providers.dart';
import '../state/providers.dart';
import '../state/sound_haptic_providers.dart';
import '../state/stats_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/achievement_share_card.dart';
import '../widgets/achievement_share_sheet.dart';
import '../widgets/ltr_app_bar.dart';
import '../widgets/progress_ring.dart';
import 'bead_skin_screen.dart';

/// Background gradient shown behind the counter — the same brand navy
/// gradient for every dhikr, for a single, consistent, professional look.
List<Color> _backgroundGradientFor(String dhikrId) {
  return const [AppTheme.navy, AppTheme.charcoalNavy];
}

/// A warm amber used for small tappable text links sitting on the white
/// info card (plain [AppTheme.gold] reads too pale against white).
const Color _linkOnWhite = AppTheme.ochre;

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

/// The label shown for a dhikr/Name in lists (the title row, and the
/// change-dhikr picker) — localized transliteration, falling back to the
/// Arabic script itself when Arabic is selected (so it's never blank).
String _displayLabelFor(Dhikr dhikr, AppLanguage lang) {
  final translit = ContentTranslations.dhikrTransliteration(dhikr, lang);
  return translit.isEmpty ? dhikr.arabic : translit;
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
  bool _infoExpanded = false;

  /// Non-null while "auto-count" is running — ticks on its own, tapping the
  /// ring for the user, until the target is reached or the user stops it.
  Timer? _autoTimer;
  bool get _autoPlaying => _autoTimer != null;

  /// Auto-count speed, as a multiplier of the base 1-tap-per-second pace —
  /// 0.5x ticks every 2s, 0.15x roughly every 6.7s, and so on. 1.5x was
  /// dropped and 0.15x added — this is meant for slow, deliberate dhikr
  /// pacing, not a race to go faster than 1x.
  double _autoSpeed = 1.0;
  static const List<double> _autoSpeedOptions = [0.15, 0.25, 0.5, 1.0];

  String _autoSpeedLabel(double speed) {
    final trimmed = speed == speed.roundToDouble()
        ? speed.toStringAsFixed(0)
        : speed.toStringAsFixed(2).replaceFirst(RegExp(r'0$'), '');
    return '${trimmed}x';
  }

  Duration get _autoTickDuration =>
      Duration(milliseconds: (1000 / _autoSpeed).round());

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
  }

  @override
  void dispose() {
    _autoTimer?.cancel();
    _bumpController.dispose();
    super.dispose();
  }

  /// Starts or stops auto-count. Each tick re-reads the live counter state
  /// (never a stale `state` captured at build time) so it always knows
  /// whether the target has already been reached.
  void _toggleAuto(Dhikr dhikr, CounterNotifier notifier, CounterState state) {
    if (_autoPlaying) {
      _stopAuto();
      return;
    }
    if (state.isComplete) return;
    setState(() {
      _autoTimer = Timer.periodic(_autoTickDuration, (_) {
        final current = ref.read(counterProvider(dhikr));
        if (current.isComplete) {
          _stopAuto();
          return;
        }
        _onTap(notifier, current);
      });
    });
  }

  void _stopAuto() {
    _autoTimer?.cancel();
    if (mounted) setState(() => _autoTimer = null);
  }

  /// Changes the auto-count speed. If auto-count is already running, the
  /// timer is restarted at the new pace (stays running, no flicker in the
  /// play/stop icon) — picking a speed before pressing play just sets the
  /// pace the next run will use.
  void _setAutoSpeed(double speed) {
    final wasPlaying = _autoPlaying;
    final dhikr = widget.dhikr;
    final notifier = ref.read(counterProvider(dhikr).notifier);
    _autoTimer?.cancel();
    setState(() {
      _autoSpeed = speed;
      if (wasPlaying) {
        _autoTimer = Timer.periodic(_autoTickDuration, (_) {
          final current = ref.read(counterProvider(dhikr));
          if (current.isComplete) {
            _stopAuto();
            return;
          }
          _onTap(notifier, current);
        });
      }
    });
  }

  /// A manual correction changes the stored totals like a tap does, so the
  /// home and statistics screens need to hear about it too.
  Future<void> _correctCount(CounterNotifier notifier, int count) async {
    await notifier.setCount(count);
    ref.invalidate(dhikrStatsProvider);
  }

  Future<void> _onTap(CounterNotifier notifier, CounterState state) async {
    if (state.isComplete) return;
    if (ref.read(hapticEnabledProvider)) HapticService.instance.tap();
    if (ref.read(soundEnabledProvider)) SoundService.instance.playTap();
    _bumpController.reverse().then((_) => _bumpController.forward());
    await notifier.tap();
    // ignore: unused_result
    ref.invalidate(dhikrStatsProvider);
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
        duration: const Duration(seconds: 4),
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
        action: SnackBarAction(
          label: S.t(lang, 'share'),
          onPressed: () => _shareBadge(badge),
        ),
      ),
    );
  }

  /// Opens the shareable "başarı kartı" (achievement card) for a badge —
  /// reachable both right when it's earned (Share action on the snackbar)
  /// and later from the Badges grid.
  Future<void> _shareBadge(AppBadge badge) async {
    final lang = ref.read(languageProvider);
    final stats = ref.read(badgeStatsProvider);
    if (!mounted) return;
    await showAchievementShareSheet(
      context,
      card: AchievementShareCard(
        kicker: S.t(lang, 'badgeEarnedKicker'),
        headline: BadgeTranslations.title(badge, lang),
        subtitle: BadgeTranslations.description(badge, lang),
        statLine: S.t(lang, 'shareStatsLine', {
          'streak': '${stats.currentStreak}',
          'total': '${stats.totalAllTime}',
        }),
        icon: Image.asset(
          badge.iconAsset,
          width: 64,
          height: 64,
          color: AppTheme.gold,
          colorBlendMode: BlendMode.srcIn,
        ),
      ),
      shareLabel: S.t(lang, 'share'),
      closeLabel: S.t(lang, 'close'),
      shareText: S.t(lang, 'shareBadgeText', {'title': BadgeTranslations.title(badge, lang)}),
    );
  }

  /// Opens the shareable achievement card for a just-completed dhikr target.
  Future<void> _shareGoalCompletion(CounterState state) async {
    final lang = ref.read(languageProvider);
    final stats = ref.read(badgeStatsProvider);
    final name = ContentTranslations.dhikrTransliteration(state.dhikr, lang);
    if (!mounted) return;
    await showAchievementShareSheet(
      context,
      card: AchievementShareCard(
        kicker: S.t(lang, 'goalCompletedKicker'),
        headline: name,
        subtitle: S.t(lang, 'recitedTimes', {'name': name, 'target': '${state.target}'}),
        statLine: S.t(lang, 'shareStatsLine', {
          'streak': '${stats.currentStreak}',
          'total': '${stats.totalAllTime}',
        }),
        icon: const Icon(Icons.auto_awesome, size: 64, color: AppTheme.gold),
      ),
      shareLabel: S.t(lang, 'share'),
      closeLabel: S.t(lang, 'close'),
      shareText: S.t(lang, 'shareGoalText', {'name': name, 'target': '${state.target}'}),
    );
  }

  void _showCompletionSheet(BuildContext context, CounterState state) {
    if (ref.read(hapticEnabledProvider)) HapticService.instance.complete();
    if (ref.read(soundEnabledProvider)) SoundService.instance.playComplete();
    // Push fresh stats to the leaderboard on this natural "win" moment;
    // best-effort, so a transient Firestore hiccup never blocks the sheet.
    syncPublicProfileStats(ref).ignore();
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
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.ios_share),
                    label: Text(S.t(lang, 'share')),
                    onPressed: () => _shareGoalCompletion(state),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: Text(S.t(lang, 'continueLabel')),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Bottom sheet letting the user jump straight to a different dhikr or
  /// Name of Allah, without going back to the Dhikrs/99 Names tab first —
  /// the "Zikri değiştir" link under the name. Scoped to whichever catalog
  /// [current] actually belongs to: from a Name of Allah, only the other
  /// 98 Names are offered; from a regular dhikr, only the dhikr list
  /// (built-in + the user's own custom ones) is — never a mixed list, so
  /// picking a replacement never means scrolling past 90-odd names that
  /// don't belong to the screen you're already on.
  Future<void> _showChangeDhikrSheet(BuildContext context, AppLanguage lang, Dhikr current) async {
    final isDivineName = current.id.startsWith('esma_');
    final all = isDivineName
        ? divineNames.map((n) => n.toDhikr()).toList()
        : ref.read(dhikrListProvider);
    var query = '';

    final selected = await showModalBottomSheet<Dhikr>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(builder: (ctx, setSheetState) {
          final q = query.trim().toLowerCase();
          final filtered = q.isEmpty
              ? all
              : all.where((d) {
                  return _displayLabelFor(d, lang).toLowerCase().contains(q) ||
                      d.transliteration.toLowerCase().contains(q) ||
                      d.arabic.contains(q);
                }).toList();
          // Draggable half-open sheet (consistent with the hamburger menu
          // and other full-content sheets): starts a bit past half height,
          // can be dragged down to a sliver or up to nearly full screen.
          return DraggableScrollableSheet(
            initialChildSize: 0.62,
            minChildSize: 0.4,
            maxChildSize: 0.94,
            expand: false,
            builder: (ctx, scrollController) => ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              child: Material(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                  child: Column(
                    children: [
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Theme.of(ctx).colorScheme.onSurface.withAlpha(40),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(S.t(lang, 'changeDhikr'), style: Theme.of(ctx).textTheme.titleMedium),
                      const SizedBox(height: 12),
                      TextField(
                        autofocus: false,
                        decoration: InputDecoration(
                          hintText: S.t(lang, 'searchDhikrHint'),
                          prefixIcon: const Icon(Icons.search),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          isDense: true,
                        ),
                        onChanged: (v) => setSheetState(() => query = v),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: ListView.builder(
                          controller: scrollController,
                          itemCount: filtered.length,
                          itemBuilder: (ctx, i) {
                            final d = filtered[i];
                            final isSelected = d.id == current.id;
                            return ListTile(
                              title: Text(_displayLabelFor(d, lang)),
                              subtitle: Text(d.arabic, textDirection: TextDirection.rtl),
                              trailing: isSelected
                                  ? const Icon(Icons.check_circle, color: AppTheme.navy)
                                  : null,
                              onTap: () => Navigator.of(ctx).pop(d),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        });
      },
    );
    if (selected != null && selected.id != current.id && context.mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => CounterScreen(dhikr: selected)),
      );
    }
  }

  /// Bottom sheet for picking a target — the "Değiştir" link next to the
  /// target number. Offers the dhikr's own presets, plus a text field for
  /// any custom number.
  Future<void> _showTargetPicker(
    BuildContext context,
    CounterNotifier notifier,
    Dhikr dhikr,
    AppLanguage lang,
  ) async {
    final customCtrl = TextEditingController();
    final selected = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Theme.of(ctx).colorScheme.onSurface.withAlpha(40),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(S.t(lang, 'chooseTarget'), style: Theme.of(ctx).textTheme.titleMedium),
              ),
              ...dhikr.targetPresets.map(
                (t) => ListTile(
                  title: Text(S.t(lang, 'reps', {'n': '$t'})),
                  onTap: () => Navigator.of(ctx).pop(t),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: customCtrl,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: S.t(lang, 'customTarget'),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () {
                        final parsed = int.tryParse(customCtrl.text.trim());
                        if (parsed != null && parsed > 0) {
                          Navigator.of(ctx).pop(parsed);
                        }
                      },
                      child: Text(S.t(lang, 'apply')),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (selected != null) {
      await notifier.changeTarget(selected);
      // The home screen shows today's count against this target.
      ref.invalidate(dhikrStatsProvider);
    }
  }

  Future<void> _confirmReset(
    BuildContext context,
    CounterNotifier notifier,
    AppLanguage lang,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(S.t(lang, 'resetCount')),
        content: Text(S.t(lang, 'resetCountConfirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(S.t(lang, 'cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(S.t(lang, 'resetCount')),
          ),
        ],
      ),
    );
    if (confirmed == true) notifier.reset();
  }

  /// Bottom sheet with the handful of settings a user is likely to want to
  /// flip mid-session (sound, haptics, bead skin) without leaving the
  /// counter and going all the way to the Settings screen.
  void _showQuickSettingsSheet(BuildContext context) {
    _stopAuto();
    showModalBottomSheet<void>(
      context: context,
      // No explicit backgroundColor here — the default Material bottom-sheet
      // surface colour already matches the active app theme (white card in
      // light mode, charcoal-navy card in dark mode), so the sheet's own
      // default text colours (also theme-driven) stay readable in both.
      // Hardcoding white here previously left titles unreadable in dark mode,
      // since the surrounding theme's default text colour is white-on-white.
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return Consumer(
          builder: (context, ref, _) {
            final lang = ref.watch(languageProvider);
            final soundEnabled = ref.watch(soundEnabledProvider);
            final hapticEnabled = ref.watch(hapticEnabledProvider);
            final beadSkin = ref.watch(beadSkinProvider);
            final onSurface = Theme.of(context).colorScheme.onSurface;
            return SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 8),
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: onSurface.withAlpha(40),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 4),
                  ListTile(
                    leading: const Icon(Icons.volume_up, color: Colors.teal),
                    title: Text(
                      S.t(lang, 'soundEffects'),
                      style: TextStyle(color: onSurface),
                    ),
                    // Switch only: no onTap here, so tapping elsewhere on the
                    // row does nothing — only the switch itself toggles it.
                    trailing: Switch.adaptive(
                      value: soundEnabled,
                      onChanged: (value) =>
                          ref.read(soundEnabledProvider.notifier).setEnabled(value),
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.vibration, color: Colors.deepOrange),
                    title: Text(
                      S.t(lang, 'hapticFeedback'),
                      style: TextStyle(color: onSurface),
                    ),
                    trailing: Switch.adaptive(
                      value: hapticEnabled,
                      onChanged: (value) =>
                          ref.read(hapticEnabledProvider.notifier).setEnabled(value),
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.auto_awesome_mosaic_rounded, color: Colors.brown),
                    title: Text(
                      S.t(lang, 'beadSkinTitle'),
                      style: TextStyle(color: onSurface),
                    ),
                    trailing: Text(
                      S.t(lang, beadSkin.labelKey),
                      style: TextStyle(color: onSurface.withAlpha(180)),
                    ),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const BeadSkinScreen()),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final dhikr = widget.dhikr;
    final state = ref.watch(counterProvider(dhikr));
    final notifier = ref.read(counterProvider(dhikr).notifier);
    final lang = ref.watch(languageProvider);
    final repo = ref.read(dhikrRepositoryProvider);
    final isFavorite = ref.watch(favoritesProvider).contains(dhikr.id);

    ref.listen(counterProvider(dhikr), (prev, next) {
      if (next.justCompleted) {
        _stopAuto();
        _showCompletionSheet(context, next);
        notifier.acknowledgeCompletion();
        unawaited(AnalyticsService.dhikrCompleted(dhikr.id, next.target));
      }
    });

    // The "what's it for" dropdown only shows the niyet (intention) now —
    // the longer description was dropped because it read as a duplicate of
    // the meaning already shown above it (both fields are only ever set
    // for the 99 Names, see DivineName.toDhikr).
    final intention = ContentTranslations.dhikrIntention(dhikr, lang);
    final hasInfo = intention != null;
    final remaining = (state.target - state.count).clamp(0, state.target);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: LtrAppBar(AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          PopupMenuButton<double>(
            tooltip: S.t(lang, 'autoSpeedTooltip'),
            initialValue: _autoSpeed,
            onSelected: _setAutoSpeed,
            itemBuilder: (context) => _autoSpeedOptions
                .map((speed) => PopupMenuItem<double>(
                      value: speed,
                      child: Text(_autoSpeedLabel(speed)),
                    ))
                .toList(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Center(
                child: Text(
                  _autoSpeedLabel(_autoSpeed),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: S.t(lang, _autoPlaying ? 'stopAutoCountTooltip' : 'autoCountTooltip'),
            onPressed: state.isComplete ? null : () => _toggleAuto(dhikr, notifier, state),
            icon: Icon(_autoPlaying ? Icons.stop_circle : Icons.play_circle_fill),
          ),
        ],
      )),
      // Scaffold gives `body` loose constraints, so a DecoratedBox here would
      // otherwise only be as tall as its scrolling content — which varies
      // per dhikr (whether it has a "what's it for" section, badges, etc.).
      // For a shorter dhikr that left a gap at the bottom, revealing the
      // Scaffold's own (light, off-white) background instead of the navy
      // gradient. SizedBox.expand forces the gradient to always fill the
      // full screen, regardless of content height.
      body: SizedBox.expand(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: _backgroundGradientFor(dhikr.id),
            ),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 8),
                // ---- Info card: name (+ inline change-dhikr icon),
                // favorite, meaning, and a collapsible "what is it recited
                // for?" — no Arabic script or TTS on this screen anymore. ----
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Card(
                    color: Colors.white,
                    elevation: 3,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Row(
                                  // Not Expanded on the name: an Expanded
                                  // Text fills the whole row, which shoves
                                  // the change-dhikr icon all the way to the
                                  // far right edge instead of sitting right
                                  // beside the name. Flexible sizes the text
                                  // to its own content (up to the available
                                  // width), so the icon lands immediately
                                  // next to it. Centered (not top-aligned)
                                  // so the icon's own vertical middle lines
                                  // up with the name text's middle, rather
                                  // than with the top of its line box.
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        _displayLabelFor(dhikr, lang),
                                        overflow: TextOverflow.ellipsis,
                                        style:
                                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                                  color: AppTheme.charcoalNavy,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    // Replaces the old "Zikri değiştir" text
                                    // link — a small icon right next to the
                                    // name does the same thing with less
                                    // visual weight.
                                    IconButton(
                                      tooltip: S.t(lang, 'changeDhikr'),
                                      visualDensity: VisualDensity.compact,
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                      onPressed: () =>
                                          _showChangeDhikrSheet(context, lang, dhikr),
                                      icon: Image.asset(
                                        'assets/icons/change_dhikr.png',
                                        width: 14,
                                        height: 14,
                                        color: _linkOnWhite,
                                        colorBlendMode: BlendMode.srcIn,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // Without visualDensity/constraints here, this
                              // IconButton keeps Material's ~48dp minimum
                              // tap target — taller than the name text next
                              // to it — which stretched this whole header
                              // row and left a big gap before the meaning
                              // text below it, even though that gap itself
                              // was only a few pixels.
                              IconButton(
                                tooltip: S.t(
                                  lang,
                                  isFavorite ? 'removeFromFavorites' : 'addToFavorites',
                                ),
                                visualDensity: VisualDensity.compact,
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                                onPressed: () =>
                                    ref.read(favoritesProvider.notifier).toggle(dhikr.id),
                                icon: Icon(
                                  isFavorite ? Icons.star : Icons.star_border,
                                  color: _linkOnWhite,
                                  size: 22,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          // Meaning is always visible now (no Arabic script,
                          // no dropdown, no TTS — just the plain meaning
                          // right under the name); the only collapsible
                          // section left is "what's it for" below.
                          Text(
                            ContentTranslations.dhikrMeaning(dhikr, lang),
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: AppTheme.charcoalNavy.withAlpha(220),
                                ),
                          ),
                          if (hasInfo) ...[
                            const SizedBox(height: 8),
                            InkWell(
                              onTap: () => setState(() => _infoExpanded = !_infoExpanded),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    S.t(lang, 'whatIsItFor'),
                                    style: const TextStyle(
                                      color: _linkOnWhite,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Icon(
                                    _infoExpanded
                                        ? Icons.keyboard_arrow_up
                                        : Icons.keyboard_arrow_down,
                                    color: _linkOnWhite,
                                  ),
                                ],
                              ),
                            ),
                            AnimatedCrossFade(
                              duration: const Duration(milliseconds: 180),
                              crossFadeState: _infoExpanded
                                  ? CrossFadeState.showFirst
                                  : CrossFadeState.showSecond,
                              firstChild: Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      S.t(lang, 'intentionLabel', {'text': intention}),
                                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                            color: AppTheme.charcoalNavy.withAlpha(200),
                                            fontStyle: FontStyle.italic,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              secondChild: const SizedBox.shrink(),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                // ---- Tap label + ring ----
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    _tapLabelFor(dhikr, lang),
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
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
                GestureDetector(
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
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    state.isComplete ? S.t(lang, 'goalReached') : S.t(lang, 'tapToContinue'),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withAlpha(220),
                        ),
                  ),
                ),
                const SizedBox(height: 12),
                // ---- Change-target link ----
                // The target count itself is already shown in the ring above
                // (e.g. "3/33"), so it isn't repeated here — only the link
                // to change it, when the dhikr has more than one preset.
                if (dhikr.targetPresets.length > 1)
                  GestureDetector(
                    onTap: () => _showTargetPicker(context, notifier, dhikr, lang),
                    // Nudged up a touch — the underline sat close enough to
                    // the baseline that the "g" descender looked clipped.
                    child: Transform.translate(
                      offset: const Offset(0, -2),
                      child: Text(
                        S.t(lang, 'changeLabel'),
                        style: const TextStyle(
                          color: AppTheme.gold,
                          fontWeight: FontWeight.w700,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 16),
                // ---- Bottom stats bar: remaining / today / total + quick
                // actions (decrease by one, reset this round) ----
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Card(
                    color: Colors.white,
                    elevation: 3,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
                      child: Row(
                        children: [
                          Expanded(
                            child: _StatColumn(
                              value: '$remaining',
                              label: S.t(lang, 'remaining'),
                            ),
                          ),
                          Container(width: 1, height: 30, color: AppTheme.charcoalNavy.withAlpha(30)),
                          Expanded(
                            child: _StatColumn(
                              value: '${repo.todayFor(dhikr.id)}',
                              label: S.t(lang, 'today'),
                            ),
                          ),
                          Container(width: 1, height: 30, color: AppTheme.charcoalNavy.withAlpha(30)),
                          Expanded(
                            child: _StatColumn(
                              value: '${repo.totalFor(dhikr.id)}',
                              label: S.t(lang, 'total'),
                            ),
                          ),
                          const SizedBox(width: 6),
                          _SquareIconButton(
                            icon: Icons.remove,
                            tooltip: S.t(lang, 'decreaseCount'),
                            onPressed: state.count > 0
                                ? () => _correctCount(notifier, state.count - 1)
                                : null,
                          ),
                          const SizedBox(width: 6),
                          _SquareIconButton(
                            icon: Icons.refresh,
                            tooltip: S.t(lang, 'resetCount'),
                            onPressed: () => _confirmReset(context, notifier, lang),
                          ),
                          const SizedBox(width: 6),
                          _SquareIconButton(
                            icon: Icons.more_vert,
                            tooltip: S.t(lang, 'quickSettingsTooltip'),
                            onPressed: () => _showQuickSettingsSheet(context),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  final String value;
  final String label;
  const _StatColumn({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppTheme.charcoalNavy,
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: AppTheme.charcoalNavy.withAlpha(170),
                fontSize: 10,
              ),
        ),
      ],
    );
  }
}

class _SquareIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  const _SquareIconButton({required this.icon, required this.tooltip, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppTheme.gold.withAlpha(50),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Icon(
              icon,
              size: 20,
              color: onPressed == null
                  ? AppTheme.charcoalNavy.withAlpha(80)
                  : AppTheme.charcoalNavy,
            ),
          ),
        ),
      ),
    );
  }
}
