// Pure-logic tests for CounterState (lib/state/providers.dart) — the
// progress/isComplete/copyWith math behind the counter screen's progress
// ring and completion sheet. No Riverpod container, Hive or Firebase
// needed: CounterState itself is a plain immutable value class.

import 'package:flutter_test/flutter_test.dart';
import 'package:zikr_quest/models/dhikr.dart';
import 'package:zikr_quest/state/providers.dart';

const _dhikr = Dhikr(
  id: 'test_dhikr',
  arabic: 'ا',
  transliteration: 'Test',
  meaning: 'Test meaning',
  targetPresets: [10],
  defaultTarget: 10,
);

void main() {
  test('progress is the count/target ratio', () {
    const state = CounterState(dhikr: _dhikr, target: 10, count: 5);
    expect(state.progress, 0.5);
    expect(state.isComplete, isFalse);
  });

  test('isComplete becomes true once count reaches target', () {
    const state = CounterState(dhikr: _dhikr, target: 10, count: 10);
    expect(state.isComplete, isTrue);
    expect(state.progress, 1.0);
  });

  test('progress never exceeds 1 even if count overshoots the target', () {
    const state = CounterState(dhikr: _dhikr, target: 10, count: 15);
    expect(state.progress, 1.0);
    expect(state.isComplete, isTrue);
  });

  test('a zero target reports zero progress instead of dividing by zero', () {
    const state = CounterState(dhikr: _dhikr, target: 0, count: 0);
    expect(state.progress, 0);
  });

  test('copyWith updates only the given fields and resets justCompleted by default', () {
    const state = CounterState(dhikr: _dhikr, target: 10, count: 3, justCompleted: true);
    final updated = state.copyWith(count: 4);
    expect(updated.count, 4);
    expect(updated.target, 10);
    expect(updated.justCompleted, isFalse);
  });

  test('copyWith can change the target independently of the count', () {
    const state = CounterState(dhikr: _dhikr, target: 10, count: 7);
    final updated = state.copyWith(target: 33);
    expect(updated.target, 33);
    expect(updated.count, 7);
  });
}
