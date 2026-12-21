import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_language.dart';
import '../l10n/nafile_translations.dart';
import '../l10n/strings.dart';
import '../state/locale_provider.dart';
import '../state/providers.dart';
import '../theme/app_theme.dart';
import '../widgets/ltr_app_bar.dart';
import '../widgets/menu_button.dart';
import 'prayer_tracker_screen.dart';

/// This tab's own index in MainShell's bottom nav (see mainShellTabIndexProvider).
const int _kNafileTabIndex = 4;

/// Lists the five obligatory (vakit) prayers followed by the common
/// voluntary (nafile) ones — name, rak'ah count, usual time window, a short
/// note, and a "Sources" dropdown with hadith/ayet citations for each. This
/// replaces the old bottom-nav "Settings" tab; Settings itself moved behind
/// the hamburger menu in [MainShell]'s app bar.
class NafileScreen extends ConsumerStatefulWidget {
  const NafileScreen({super.key});

  @override
  ConsumerState<NafileScreen> createState() => _NafileScreenState();
}

class _NafileScreenState extends ConsumerState<NafileScreen> {
  // A single open card id rather than a Set: opening one nafile prayer's
  // detail now closes whichever other one was open, accordion-style.
  String? _expandedId;
  final Set<String> _sourcesExpanded = {};

  Widget _sectionLabel(BuildContext context, String text) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: isDark ? Colors.white70 : AppTheme.charcoalNavy.withAlpha(170),
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
      ),
    );
  }

  Widget _prayerCard(BuildContext context, AppLanguage lang, NafilePrayer prayer) {
    final isExpanded = _expandedId == prayer.id;
    final sourcesOpen = _sourcesExpanded.contains(prayer.id);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // "Sources" (hadith/ayet citations) used plain navy text and icons —
    // fine on the light Card background this screen always used to have,
    // unreadable once the Card itself goes dark in dark mode.
    final sourcesAccent = isDark ? AppTheme.gold : AppTheme.navy;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => setState(() {
          if (isExpanded) {
            _expandedId = null;
          } else {
            // Opening a different card closes whatever was open — only one
            // nafile prayer's detail is expanded at a time — and its own
            // "Sources" dropdown collapses with it so it doesn't reopen
            // pre-expanded next time this card is tapped.
            _sourcesExpanded.remove(_expandedId);
            _expandedId = prayer.id;
          }
        }),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      prayer.localizedName(lang),
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  Icon(
                    isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    color: AppTheme.ochre,
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                prayer.localizedRekat(lang),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              AnimatedCrossFade(
                duration: const Duration(milliseconds: 180),
                crossFadeState: isExpanded ? CrossFadeState.showFirst : CrossFadeState.showSecond,
                firstChild: Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.schedule, size: 16, color: AppTheme.sage),
                          const SizedBox(width: 6),
                          Expanded(child: Text(prayer.localizedBestTime(lang))),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(prayer.localizedDescription(lang)),
                      if (prayer.sources.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        InkWell(
                          onTap: () => setState(() {
                            if (sourcesOpen) {
                              _sourcesExpanded.remove(prayer.id);
                            } else {
                              _sourcesExpanded.add(prayer.id);
                            }
                          }),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.menu_book_outlined, size: 15, color: sourcesAccent),
                              const SizedBox(width: 6),
                              Text(
                                S.t(lang, 'sourcesLabel'),
                                style: TextStyle(
                                  color: sourcesAccent,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Icon(
                                sourcesOpen ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                                size: 18,
                                color: sourcesAccent,
                              ),
                            ],
                          ),
                        ),
                        // A plain conditional rather than AnimatedCrossFade:
                        // nested inside the outer card's own CrossFade and
                        // this Card's Clip.antiAlias, the animated version
                        // could settle on an under-measured height mid-
                        // transition and clip the last source line instead
                        // of showing a resize — a longer citation list just
                        // silently lost text with no overflow warning
                        // (clipBehavior suppresses that banner too). A
                        // plain if lets the column size to its real content
                        // every time, at the cost of the fade-in.
                        if (sourcesOpen)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: prayer.sources
                                  .map((s) => Padding(
                                        padding: const EdgeInsets.only(bottom: 2),
                                        child: Text(
                                          s,
                                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                                color: isDark
                                                    ? Colors.white70
                                                    : AppTheme.charcoalNavy.withAlpha(190),
                                                fontStyle: FontStyle.italic,
                                              ),
                                        ),
                                      ))
                                  .toList(),
                            ),
                          ),
                      ],
                    ],
                  ),
                ),
                secondChild: const SizedBox(width: double.infinity),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The 5 obligatory (vakit) prayers, collapsed into a single compact
  /// card — just name + rak'ah count per row, no expand/description/
  /// sources. Unlike the nafile prayers, these don't need much explaining;
  /// what's actually useful about them (did you pray it, kaza reminders)
  /// lives in the prayer tracker calendar above, not in a detail dropdown.
  Widget _vakitSummaryCard(BuildContext context, AppLanguage lang) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        // Stretch: without this, each row below shrink-wraps to its own
        // text width (the Padding/Column pair has nothing forcing it
        // wider) and this outer Column's default CrossAxisAlignment.center
        // then centers that narrower block in the card — exactly the
        // "short rows look centered, the one long row looks fine" bug
        // reported. Stretching every row to the card's full width first
        // is what makes the inner Column's CrossAxisAlignment.start
        // actually flush the text to the left edge.
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < vakitPrayers.length; i++) ...[
            if (i > 0) const Divider(height: 1),
            // Name and rak'ah count are stacked rather than put side by
            // side (e.g. in a ListTile's title/trailing) — some languages'
            // rak'ah text runs long (Isha's "4 sunnah + 4 fard + 2 sunnah +
            // 3 witr rak'ahs"), and a trailing widget with no width limit
            // of its own claims however much space it needs, which then
            // squeezed the name down to almost nothing and made it wrap
            // one letter per line. Stacked, each line gets the full card
            // width and just wraps normally regardless of language.
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    vakitPrayers[i].localizedName(lang),
                    textAlign: TextAlign.start,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    vakitPrayers[i].localizedRekat(lang),
                    textAlign: TextAlign.start,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: isDark ? Colors.white70 : null,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    // This tab stays mounted in MainShell's IndexedStack even while another
    // tab is showing, so leaving it the normal way (switching tabs) never
    // disposes this State — without this, the expanded prayer card and its
    // "Sources" dropdown would still be open the next time this tab is
    // shown. Collapsing them the moment the user switches away (rather than
    // waiting until they come back) means the tab is always found closed.
    ref.listen<int>(mainShellTabIndexProvider, (previous, next) {
      if (previous == _kNafileTabIndex && next != _kNafileTabIndex) {
        setState(() {
          _expandedId = null;
          _sourcesExpanded.clear();
        });
      }
    });
    return Scaffold(
      appBar: LtrAppBar(AppBar(
        leading: const MenuButton(),
        title: Text(S.t(lang, 'nafileTitle')),
      )),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, AppTheme.navBarClearance),
        children: [
          // Entry point into the prayer tracker calendar (vakit + nafile).
          Card(
            color: AppTheme.navy,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const PrayerTrackerScreen()),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_month_rounded, color: Colors.white),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        S.t(lang, 'prayerTrackerTitle'),
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                      ),
                    ),
                    const Icon(Icons.chevron_right, color: Colors.white70),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          _sectionLabel(context, S.t(lang, 'vakitPrayersSection')),
          _vakitSummaryCard(context, lang),
          const SizedBox(height: 18),
          _sectionLabel(context, S.t(lang, 'nafilePrayersSection')),
          ...nafilePrayers.map((p) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _prayerCard(context, lang, p),
              )),
        ],
      ),
    );
  }
}
