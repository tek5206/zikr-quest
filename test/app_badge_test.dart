// Pure-logic tests for evaluateEarnedBadges (lib/models/app_badge.dart) —
// the rule set deciding which badges a given set of stats has earned. No
// Riverpod container, Hive or Firebase needed: BadgeStats is a plain
// immutable value class and evaluateEarnedBadges is a pure function.

import 'package:flutter_test/flutter_test.dart';
import 'package:zikr_quest/models/app_badge.dart';

BadgeStats _stats({
  int totalAllTime = 0,
  int todayTotal = 0,
  int weekTotal = 0,
  int monthTotal = 0,
  int currentStreak = 0,
  int dailyTarget = 100,
  int weeklyTarget = 700,
  int monthlyTarget = 3000,
  bool allNamesComplete = false,
}) {
  return BadgeStats(
    totalAllTime: totalAllTime,
    todayTotal: todayTotal,
    weekTotal: weekTotal,
    monthTotal: monthTotal,
    currentStreak: currentStreak,
    dailyTarget: dailyTarget,
    weeklyTarget: weeklyTarget,
    monthlyTarget: monthlyTarget,
    allNamesComplete: allNamesComplete,
  );
}

void main() {
  test('no badges are earned from a fresh, all-zero stats', () {
    final earned = evaluateEarnedBadges(_stats());
    expect(earned, isEmpty);
  });

  test('total-count badges unlock at their exact thresholds', () {
    expect(evaluateEarnedBadges(_stats(totalAllTime: 99)), isNot(contains('first_100')));
    expect(evaluateEarnedBadges(_stats(totalAllTime: 100)), contains('first_100'));
    expect(evaluateEarnedBadges(_stats(totalAllTime: 1000)), contains('total_1000'));
    expect(evaluateEarnedBadges(_stats(totalAllTime: 10000)), contains('total_10000'));
  });

  test('higher total-count badges also keep the lower ones (thresholds stack)', () {
    final earned = evaluateEarnedBadges(_stats(totalAllTime: 10000));
    expect(earned, containsAll(['first_100', 'total_1000', 'total_10000']));
  });

  test('streak badges unlock at 7 and 30 days, not before', () {
    expect(evaluateEarnedBadges(_stats(currentStreak: 6)), isNot(contains('streak_7')));
    expect(evaluateEarnedBadges(_stats(currentStreak: 7)), contains('streak_7'));
    expect(evaluateEarnedBadges(_stats(currentStreak: 29)), isNot(contains('streak_30')));
    expect(evaluateEarnedBadges(_stats(currentStreak: 30)), contains('streak_30'));
  });

  test('daily/weekly/monthly goal badges require reaching their own target', () {
    final earned = evaluateEarnedBadges(
      _stats(todayTotal: 100, dailyTarget: 100, weekTotal: 699, weeklyTarget: 700),
    );
    expect(earned, contains('daily_target'));
    expect(earned, isNot(contains('weekly_target')));
  });

  test('a zero target never counts as completed (no divide-by-zero false positive)', () {
    final earned = evaluateEarnedBadges(
      _stats(todayTotal: 0, dailyTarget: 0, weekTotal: 0, weeklyTarget: 0),
    );
    expect(earned, isNot(contains('daily_target')));
    expect(earned, isNot(contains('weekly_target')));
  });

  test('names_completionist tracks the allNamesComplete flag directly', () {
    expect(evaluateEarnedBadges(_stats(allNamesComplete: false)), isNot(contains('names_completionist')));
    expect(evaluateEarnedBadges(_stats(allNamesComplete: true)), contains('names_completionist'));
  });

  test('every returned id is a real, known badge id', () {
    final earned = evaluateEarnedBadges(_stats(
      totalAllTime: 10000,
      currentStreak: 30,
      todayTotal: 100,
      dailyTarget: 100,
      weekTotal: 700,
      weeklyTarget: 700,
      monthTotal: 3000,
      monthlyTarget: 3000,
      allNamesComplete: true,
    ));
    final knownIds = allBadges.map((b) => b.id).toSet();
    expect(earned.difference(knownIds), isEmpty);
    // And with everything maxed out, all 9 badges should be earned.
    expect(earned.length, allBadges.length);
  });
}
