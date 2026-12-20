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

  /// A day "needs attention" if it has a missed vakit prayer whose qada
  /// hasn't been marked done yet — shown as a small red dot on the grid.
  bool _dayHasPendingQada(DateTime day) {
    final repo = ref.read(dhikrRepositoryProvider);
    for (final p in vakitPrayers) {
      if (repo.isPrayerMissed(day, p.id) && !repo.isQadaDone(day, p.id)) {
        return true;
      }
    }
    return false;
  }

  /// A day has any nafile prayed, shown as a small gold dot.
  bool _dayHasNafile(DateTime day) {
    final repo = ref.read(dhikrRepositoryProvider);
    for (final p in nafilePrayers) {
      if (repo.isNafileDone(day, p.id)) return true;
    }
    return false;
  }

  void _refresh() {
    setState(() {});
    // ignore: unused_result
    ref.invalidate(pendingQadaCountProvider);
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
                                  color: AppTheme.charcoalNavy.withAlpha(140),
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
                final hasPendingQada = _dayHasPendingQada(day);
                final hasNafile = _dayHasNafile(day);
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
                            color: isSelected ? Colors.white : AppTheme.charcoalNavy,
                            fontWeight: isSelected || isToday ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                        if (hasPendingQada || hasNafile) ...[
                          const SizedBox(height: 2),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (hasPendingQada)
                                Container(
                                  width: 5,
                                  height: 5,
                                  margin: const EdgeInsets.symmetric(horizontal: 1),
                                  decoration: const BoxDecoration(
                                    color: Colors.redAccent,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              if (hasNafile)
                                Container(
                                  width: 5,
                                  height: 5,
                                  margin: const EdgeInsets.symmetric(horizontal: 1),
                                  decoration: BoxDecoration(
                                    color: isSelected ? Colors.white : AppTheme.gold,
                                    shape: BoxShape.circle,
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
                const SizedBox(height: 10),
                Text(
                  S.t(lang, 'vakitPrayersSection'),
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: AppTheme.charcoalNavy.withAlpha(170),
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
                        color: AppTheme.charcoalNavy.withAlpha(170),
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
