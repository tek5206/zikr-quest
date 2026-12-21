import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_language.dart';
import '../l10n/nafile_translations.dart';
import '../l10n/strings.dart';
import '../state/locale_provider.dart';
import '../state/profile_providers.dart';
import '../state/providers.dart';
import '../theme/app_theme.dart';
import '../widgets/app_switch.dart';
import '../widgets/ltr_app_bar.dart';

/// A simple, dependency-free month calendar for tracking prayers.
///
/// The five obligatory (vakit) prayers are assumed prayed by default — the
/// user only has to act when they actually missed one, marking it so it
/// shows up as pending until they mark its qada (make-up) done. Voluntary
/// (nafile) prayers work the opposite way: nothing is assumed, and marking
/// one simply logs that it was prayed that day — there's no "missed" state
/// for something that was never obligatory.
class PrayerTrackerScreen extends ConsumerStatefulWidget {
  const PrayerTrackerScreen({super.key});

  @override
  ConsumerState<PrayerTrackerScreen> createState() => _PrayerTrackerScreenState();
}

class _PrayerTrackerScreenState extends ConsumerState<PrayerTrackerScreen> {
  late DateTime _visibleMonth;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _visibleMonth = DateTime(now.year, now.month);
    _selectedDate = DateTime(now.year, now.month, now.day);
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// How many vakit prayers are marked missed on [day] — 0 means every
  /// vakit prayer is assumed prayed (the default), which is what a green
  /// dot on the grid represents; anything above 0 is red (or yellow once
  /// every missed one's qada is done — see [_dayDotColor]).
  int _missedCountOn(DateTime day) {
    final repo = ref.read(dhikrRepositoryProvider);
    var count = 0;
    for (final p in vakitPrayers) {
      if (repo.isPrayerMissed(day, p.id)) count++;
    }
    return count;
  }

  /// Among the vakit prayers marked missed on [day], how many already have
  /// their qada (make-up) marked done.
  int _qadaDoneCountOn(DateTime day) {
    final repo = ref.read(dhikrRepositoryProvider);
    var count = 0;
    for (final p in vakitPrayers) {
      if (repo.isPrayerMissed(day, p.id) && repo.isQadaDone(day, p.id)) count++;
    }
    return count;
  }

  /// The calendar grid's main status dot colour for [day]:
  ///  - green ([AppTheme.sage]) — every vakit prayer prayed on time
  ///  - yellow ([AppTheme.gold]) — one or more were missed, but their qada
  ///    (make-up) is now done
  ///  - red (`Colors.redAccent`) — one or more missed and still outstanding
  Color _dayDotColor(DateTime day) {
    final missed = _missedCountOn(day);
    if (missed == 0) return AppTheme.sage;
    final qadaDone = _qadaDoneCountOn(day);
    return qadaDone >= missed ? AppTheme.gold : Colors.redAccent;
  }

  /// How many distinct nafile (voluntary) prayers were done on [day] — 0
  /// means none, shown as no indicator at all (nafile is opt-in, so
  /// "nothing done" isn't a status worth marking, unlike a missed vakit
  /// prayer). 1 shows a single small gold dot; 2 or more shows two, so a
  /// day with several nafile prayed is visibly distinct from a day with
  /// just one.
  int _nafileDoneCountOn(DateTime day) {
    final repo = ref.read(dhikrRepositoryProvider);
    var count = 0;
    for (final p in nafilePrayers) {
      if (repo.isNafileDone(day, p.id)) count++;
    }
    return count;
  }

  void _refresh() {
    setState(() {});
    // ignore: unused_result
    ref.invalidate(pendingQadaCountProvider);
    // ignore: unused_result
    ref.invalidate(pendingQadaRecordsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final monthLabel = '${S.t(lang, 'mo_${_visibleMonth.month}')} ${_visibleMonth.year}';
    final firstOfMonth = DateTime(_visibleMonth.year, _visibleMonth.month, 1);
    final daysInMonth = DateTime(_visibleMonth.year, _visibleMonth.month + 1, 0).day;
    // Monday = 0 .. Sunday = 6, so the grid always starts on Monday.
    final leadingBlanks = (firstOfMonth.weekday + 6) % 7;
    final today = DateTime.now();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: LtrAppBar(AppBar(title: Text(S.t(lang, 'prayerTrackerTitle')))),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () => setState(() {
                    _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month - 1);
                  }),
                ),
                Expanded(
                  child: Text(
                    monthLabel,
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () => setState(() {
                    _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month + 1);
                  }),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: _weekdayLabels(lang)
                  .map((l) => Expanded(
                        child: Center(
                          child: Text(
                            l,
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: isDark ? Colors.white60 : AppTheme.charcoalNavy.withAlpha(140),
                                ),
                          ),
                        ),
                      ))
                  .toList(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                childAspectRatio: 1,
              ),
              itemCount: leadingBlanks + daysInMonth,
              itemBuilder: (context, index) {
                if (index < leadingBlanks) return const SizedBox.shrink();
                final day = DateTime(_visibleMonth.year, _visibleMonth.month, index - leadingBlanks + 1);
                final isSelected = _isSameDay(day, _selectedDate);
                final isToday = _isSameDay(day, today);
                final isFuture = day.isAfter(DateTime(today.year, today.month, today.day));
                final missedCount = _missedCountOn(day);
                // A future day with nothing recorded shows no vakit dot —
                // there's genuinely nothing to report yet, and a default
                // green dot would wrongly read as "already prayed". But if
                // a vakit was explicitly marked missed on that day (e.g. a
                // future date the user tapped ahead to while testing, or
                // just browsing ahead), its status should still show and
                // keep responding to qada exactly like any other day —
                // red while outstanding, gold once the qada is done.
                final showVakitDot = !isFuture || missedCount > 0;
                final dotColor = _dayDotColor(day);
                final nafileCount = _nafileDoneCountOn(day);
                return InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => setState(() => _selectedDate = day),
                  child: Container(
                    margin: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: isSelected ? AppTheme.navy : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                      border: isToday && !isSelected
                          ? Border.all(color: AppTheme.gold, width: 1.4)
                          : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${day.day}',
                          style: TextStyle(
                            // Unselected cells sit on the Card's own
                            // theme-adaptive background, so the fixed dark
                            // navy was unreadable in dark mode.
                            color: isSelected
                                ? Colors.white
                                : (isDark ? Colors.white : AppTheme.charcoalNavy),
                            fontWeight: isSelected || isToday ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                        if (showVakitDot || nafileCount > 0) ...[
                          const SizedBox(height: 2),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (showVakitDot)
                                Container(
                                  width: 5,
                                  height: 5,
                                  margin: const EdgeInsets.symmetric(horizontal: 1),
                                  decoration: BoxDecoration(
                                    color: dotColor,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              // One dot per nafile prayed that day, capped at
                              // two — a day with two or more reads visibly
                              // different from a day with just one, without
                              // needing to count past "several" in a 5px dot.
                              for (var i = 0; i < nafileCount.clamp(0, 2); i++)
                                Container(
                                  width: 5,
                                  height: 5,
                                  margin: const EdgeInsets.symmetric(horizontal: 1),
                                  decoration: BoxDecoration(
                                    // A distinct blue, not gold — gold is
                                    // already "qada done" on the main status
                                    // dot, and the two read as the same
                                    // thing when they're the same colour.
                                    // Fixed (not theme-swapped) in both
                                    // modes — this used to turn white on the
                                    // selected day, which read as a dark-
                                    // mode bug (today's cell starts out
                                    // selected), even though the colour
                                    // itself never changed with the theme.
                                    color: AppTheme.nafileAccent,
                                    shape: BoxShape.circle,
                                    border: isSelected
                                        ? Border.all(color: Colors.white, width: 0.6)
                                        : null,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Wrap(
              spacing: 14,
              runSpacing: 4,
              alignment: WrapAlignment.center,
              children: [
                _legendDot(context, AppTheme.sage, S.t(lang, 'legendPrayedDot')),
                _legendDot(context, AppTheme.gold, S.t(lang, 'legendQadaDoneDot')),
                _legendDot(context, Colors.redAccent, S.t(lang, 'legendMissedDot')),
                _legendDot(context, AppTheme.nafileAccent, S.t(lang, 'legendNafileDot')),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, AppTheme.navBarClearance),
              children: [
                Text(
                  _fullDateLabel(lang, _selectedDate),
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                if (!_selectedDate.isAfter(DateTime(today.year, today.month, today.day)) ||
                    _missedCountOn(_selectedDate) > 0) ...[
                  const SizedBox(height: 4),
                  Builder(builder: (context) {
                    final missed = _missedCountOn(_selectedDate);
                    return Text(
                      missed == 0
                          ? S.t(lang, 'dayStatusPrayedNote')
                          : missed == 1
                              ? S.t(lang, 'dayStatusMissedOneNote')
                              : S.t(lang, 'dayStatusMissedManyNote', {'count': '$missed'}),
                      style: TextStyle(
                        color: missed > 0 ? Colors.redAccent : AppTheme.sage,
                        fontWeight: FontWeight.w600,
                        fontSize: 12.5,
                      ),
                    );
                  }),
                ],
                const SizedBox(height: 10),
                Text(
                  S.t(lang, 'vakitPrayersSection'),
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: isDark ? Colors.white70 : AppTheme.charcoalNavy.withAlpha(170),
                      ),
                ),
                const SizedBox(height: 4),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: vakitPrayers
                        .map((p) => _vakitRow(context, lang, p))
                        .toList(),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  S.t(lang, 'nafilePrayersSection'),
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: isDark ? Colors.white70 : AppTheme.charcoalNavy.withAlpha(170),
                      ),
                ),
                const SizedBox(height: 4),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: nafilePrayers
                        .map((p) => _nafileRow(context, lang, p))
                        .toList(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _legendDot(BuildContext context, Color color, String label) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: isDark ? Colors.white70 : AppTheme.charcoalNavy.withAlpha(170),
              ),
        ),
      ],
    );
  }

  // Built from this file's own 'wd_<n>' abbreviations rather than intl's
  // locale-aware DateFormat: the app never calls initializeDateFormatting,
  // so DateFormat.E(lang.code) would throw for every locale but 'en' (see
  // pdf_report_service.dart, which hits the same constraint for dates).
  List<String> _weekdayLabels(AppLanguage lang) =>
      List.generate(7, (i) => S.t(lang, 'wd_${i + 1}'));

  String _fullDateLabel(AppLanguage lang, DateTime date) =>
      '${S.t(lang, 'wd_${(date.weekday)}')}, ${date.day} ${S.t(lang, 'mo_${date.month}')} ${date.year}';

  Widget _vakitRow(BuildContext context, AppLanguage lang, NafilePrayer p) {
    final repo = ref.read(dhikrRepositoryProvider);
    final missed = repo.isPrayerMissed(_selectedDate, p.id);
    final qadaDone = repo.isQadaDone(_selectedDate, p.id);
    return Column(
      children: [
        ListTile(
          dense: true,
          title: Text(p.localizedName(lang)),
          subtitle: Text(
            missed ? S.t(lang, 'prayerMissedLabel') : S.t(lang, 'prayerPrayedLabel'),
            style: TextStyle(color: missed ? Colors.redAccent : AppTheme.sage),
          ),
          trailing: AppSwitch(
            value: !missed,
            onChanged: (prayed) async {
              await repo.setPrayerMissed(_selectedDate, p.id, !prayed);
              _refresh();
            },
          ),
        ),
        if (missed)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(
              children: [
                Expanded(child: Text(S.t(lang, 'qadaLabel'))),
                AppSwitch(
                  value: qadaDone,
                  onChanged: (done) async {
                    await repo.setQadaDone(_selectedDate, p.id, done);
                    _refresh();
                  },
                ),
              ],
            ),
          ),
        const Divider(height: 1),
      ],
    );
  }

  Widget _nafileRow(BuildContext context, AppLanguage lang, NafilePrayer p) {
    final repo = ref.read(dhikrRepositoryProvider);
    final done = repo.isNafileDone(_selectedDate, p.id);
    return Column(
      children: [
        ListTile(
          dense: true,
          title: Text(p.localizedName(lang)),
          trailing: AppSwitch(
            value: done,
            onChanged: (value) async {
              await repo.setNafileDone(_selectedDate, p.id, value);
              _refresh();
            },
          ),
        ),
        const Divider(height: 1),
      ],
    );
  }
}
