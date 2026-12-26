import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'providers.dart';

/// Snapshot of everything the Statistics screen's charts and summary cards
/// need, computed from the local Hive data. Re-read on every dhikr tap (see
/// `CounterScreen._onTap`, which invalidates [dhikrStatsProvider]).
class DhikrStats {
  /// Totals for each of the last 7 days (all dhikrs combined), oldest
  /// first — last element is today.
  final List<int> daily;

  /// Totals for each of the last 8 weeks (all dhikrs combined), oldest
  /// first — last element is the 7 days ending today.
  final List<int> weekly;

  /// Totals for each of the last 6 calendar months (all dhikrs combined),
  /// oldest first — last element is the current month to date.
  final List<int> monthly;

  /// The most-recited dhikrs (by all-time total), highest first.
  final List<MapEntry<String, int>> topDhikrs;

  /// Distinct calendar days (all time) with at least one dhikr recorded.
  final int activeDaysCount;

  final int totalAllTime;
  final int currentStreak;
  final int longestStreak;

  /// Today's combined total across every dhikr type, and the id of the
  /// dhikr (or 99-Names entry) most recently tapped — both read by the
  /// Home dashboard. Kept here rather than read straight off the
  /// repository in that screen so a tap anywhere refreshes them too (see
  /// `CounterScreen._onTap`, which invalidates this whole provider).
  final int todayTotal;
  final String? lastActiveDhikrId;

  /// Every dhikr counted today / ever, highest first — the Home dashboard's
  /// two rings (see `DhikrSummary`).
  final List<MapEntry<String, int>> todayByDhikr;
  final List<MapEntry<String, int>> allTimeByDhikr;

  /// Today's count of [lastActiveDhikrId], 0 if there is none.
  final int lastDhikrToday;

  /// Daily counts of the most-recited dhikr over the last 7 days, oldest
  /// first; empty until something has been counted.
  final List<int> mostPulledWeek;

  /// Percentage change between the last 7 days and the 7 days before that
  /// (e.g. 25.0 means a 25% increase); null when there is nothing to
  /// compare against (previous week had zero activity).
  final double? weekChangePercent;

  /// How many distinct nafile (voluntary) prayers were done on each of the
  /// last 7 days, oldest first — last element is today. Same shape as
  /// [daily], just for nafile prayers instead of dhikr taps.
  final List<int> nafileDaily;

  /// Totals for each of the last 8 rolling 7-day buckets (nafile prayers
  /// done, combined), oldest first — the nafile counterpart of [weekly].
  /// Free, same as [nafileDaily].
  final List<int> nafileWeekly;

  /// Totals for each of the last 6 calendar months (nafile prayers done,
  /// combined), oldest first — the nafile counterpart of [monthly].
  /// Premium-locked (see `stats_screen.dart`'s `isLocked` wiring).
  final List<int> nafileMonthly;

  /// Which nafile prayers were done this week and how many times (out of
  /// the last 7 days), highest first — only ones prayed at least once.
  final List<MapEntry<String, int>> nafileWeeklyBreakdown;

  const DhikrStats({
    required this.daily,
    required this.weekly,
    required this.monthly,
    required this.topDhikrs,
    required this.activeDaysCount,
    required this.totalAllTime,
    required this.currentStreak,
    required this.longestStreak,
    required this.weekChangePercent,
    required this.todayTotal,
    required this.lastActiveDhikrId,
    required this.todayByDhikr,
    required this.allTimeByDhikr,
    required this.lastDhikrToday,
    required this.mostPulledWeek,
    required this.nafileDaily,
    required this.nafileWeekly,
    required this.nafileMonthly,
    required this.nafileWeeklyBreakdown,
  });
}

/// The calendar day the stats were last computed for. The home screen's
/// prayer card moves it on (it already checks the clock every minute and on
/// resume), so "today" doesn't keep showing yesterday's count overnight.
final statsDayProvider = StateProvider<DateTime>((ref) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
});

final dhikrStatsProvider = Provider<DhikrStats>((ref) {
  final repo = ref.watch(dhikrRepositoryProvider);
  // Deleting a custom dhikr removes its counts too, so recompute then.
  ref.watch(customDhikrsProvider);
  ref.watch(statsDayProvider);
  final thisWeek = repo.weekTotalAll;
  final prevWeek = repo.previousWeekTotalAll;
  final change = prevWeek == 0 ? null : ((thisWeek - prevWeek) / prevWeek) * 100;
  final allTime = repo.topDhikrTotals(topN: null);
  final lastId = repo.lastActiveDhikrId;
  return DhikrStats(
    daily: repo.dailyTotalsSeries(days: 7),
    weekly: repo.weeklyTotalsSeries(weeks: 8),
    monthly: repo.monthlyTotalsSeries(months: 6),
    topDhikrs: allTime.take(5).toList(),
    activeDaysCount: repo.activeDaysCount,
    totalAllTime: repo.totalAllTime,
    currentStreak: repo.currentStreak,
    longestStreak: repo.longestStreak,
    weekChangePercent: change,
    todayTotal: repo.todayTotalAll,
    lastActiveDhikrId: lastId,
    todayByDhikr: repo.todayDhikrTotals(),
    allTimeByDhikr: allTime,
    lastDhikrToday: lastId == null ? 0 : repo.todayFor(lastId),
    mostPulledWeek:
        allTime.isEmpty ? const [] : repo.dailySeriesFor(allTime.first.key, days: 7),
    nafileDaily: repo.nafileDailyTotalsSeries(days: 7),
    nafileWeekly: repo.nafileWeeklyTotalsSeries(weeks: 8),
    nafileMonthly: repo.nafileMonthlyTotalsSeries(months: 6),
    nafileWeeklyBreakdown: repo.nafileWeeklyBreakdown(days: 7),
  );
});
