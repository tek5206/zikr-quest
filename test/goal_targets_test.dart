// Pure-logic tests for GoalTargets (lib/models/goal_targets.dart) —
// defaults, copyWith, the per-dhikr target map, and Firestore
// map round-tripping. No Hive or Firebase needed: GoalTargets is a plain
// immutable value class with hand-written toMap/fromMap.

import 'package:flutter_test/flutter_test.dart';
import 'package:zikr_quest/models/goal_targets.dart';

void main() {
  test('default targets match the documented starting values', () {
    const targets = GoalTargets();
    expect(targets.dailyTarget, 100);
    expect(targets.weeklyTarget, 700);
    expect(targets.monthlyTarget, 3000);
    expect(targets.dhikrTargets, isEmpty);
  });

  test('copyWith only changes the given fields', () {
    const targets = GoalTargets(dailyTarget: 50, weeklyTarget: 300, monthlyTarget: 1200);
    final updated = targets.copyWith(dailyTarget: 150);
    expect(updated.dailyTarget, 150);
    expect(updated.weeklyTarget, 300);
    expect(updated.monthlyTarget, 1200);
  });

  test('withDhikrTarget adds a per-dhikr goal without touching others', () {
    const targets = GoalTargets();
    final updated = targets.withDhikrTarget('subhanallah', 300);
    expect(updated.dhikrTargets['subhanallah'], 300);
    expect(updated.dailyTarget, targets.dailyTarget);
  });

  test('withDhikrTarget can set goals for several dhikrs independently', () {
    final targets = const GoalTargets()
        .withDhikrTarget('subhanallah', 300)
        .withDhikrTarget('elhamdulillah', 500);
    expect(targets.dhikrTargets, {'subhanallah': 300, 'elhamdulillah': 500});
  });

  test('withDhikrTarget(id, null) removes that dhikr\'s goal', () {
    final withGoal = const GoalTargets().withDhikrTarget('subhanallah', 300);
    final cleared = withGoal.withDhikrTarget('subhanallah', null);
    expect(cleared.dhikrTargets, isEmpty);
  });

  test('withDhikrTarget treats zero or negative targets as clearing the goal', () {
    final withGoal = const GoalTargets().withDhikrTarget('subhanallah', 300);
    expect(withGoal.withDhikrTarget('subhanallah', 0).dhikrTargets, isEmpty);
    expect(withGoal.withDhikrTarget('subhanallah', -5).dhikrTargets, isEmpty);
  });

  test('toMap/fromMap round-trips every field, including per-dhikr goals', () {
    final original = const GoalTargets(dailyTarget: 150, weeklyTarget: 900, monthlyTarget: 4000)
        .withDhikrTarget('subhanallah', 300)
        .withDhikrTarget('estagfirullah', 1000);

    final restored = GoalTargets.fromMap(original.toMap());

    expect(restored.dailyTarget, original.dailyTarget);
    expect(restored.weeklyTarget, original.weeklyTarget);
    expect(restored.monthlyTarget, original.monthlyTarget);
    expect(restored.dhikrTargets, original.dhikrTargets);
  });

  test('fromMap(null) falls back to the defaults (e.g. a brand-new user doc)', () {
    final targets = GoalTargets.fromMap(null);
    expect(targets.dailyTarget, 100);
    expect(targets.dhikrTargets, isEmpty);
  });

  test('fromMap tolerates a missing dhikrTargets key (pre-feature user docs)', () {
    final targets = GoalTargets.fromMap({
      'dailyTarget': 200,
      'weeklyTarget': 1000,
      'monthlyTarget': 5000,
    });
    expect(targets.dailyTarget, 200);
    expect(targets.dhikrTargets, isEmpty);
  });

  test('fromMap reads Firestore\'s numeric types (int) for nested dhikr targets', () {
    // Firestore round-trips numbers as `num`/`int`, not always `int` literally
    // in every SDK layer — fromMap must call .toInt() rather than assume int.
    final targets = GoalTargets.fromMap({
      'dailyTarget': 100,
      'weeklyTarget': 700,
      'monthlyTarget': 3000,
      'dhikrTargets': {'subhanallah': 300},
    });
    expect(targets.dhikrTargets['subhanallah'], 300);
  });
}
