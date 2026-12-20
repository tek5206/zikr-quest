import 'package:flutter_test/flutter_test.dart';
import 'package:zikr_quest/models/reminder.dart';
import 'package:zikr_quest/services/reminder_scheduling.dart';

void main() {
  group('nextFireTime', () {
    test('schedules later today when the time has not passed yet', () {
      final reminder = const Reminder(id: 'r1', hour: 20, minute: 0);
      final now = DateTime(2026, 3, 10, 7, 30); // 07:30, target is 20:00
      final next = nextFireTime(reminder, now);

      expect(next, DateTime(2026, 3, 10, 20, 0));
    });

    test('rolls over to tomorrow when the time has already passed today', () {
      final reminder = const Reminder(id: 'r1', hour: 7, minute: 30);
      final now = DateTime(2026, 3, 10, 20, 0); // 20:00, target was 07:30
      final next = nextFireTime(reminder, now);

      expect(next, DateTime(2026, 3, 11, 7, 30));
    });

    test('rolls over when exactly at the target minute (not strictly after)', () {
      // isBefore(now) is false when scheduled == now, so this should NOT
      // roll to tomorrow — it should fire right now/immediately.
      final reminder = const Reminder(id: 'r1', hour: 9, minute: 15);
      final now = DateTime(2026, 3, 10, 9, 15);
      final next = nextFireTime(reminder, now);

      expect(next, DateTime(2026, 3, 10, 9, 15));
    });

    test('handles the month-end rollover correctly', () {
      final reminder = const Reminder(id: 'r1', hour: 6, minute: 0);
      final now = DateTime(2026, 1, 31, 23, 59);
      final next = nextFireTime(reminder, now);

      expect(next, DateTime(2026, 2, 1, 6, 0));
    });

    test('handles the year-end rollover correctly', () {
      final reminder = const Reminder(id: 'r1', hour: 0, minute: 0);
      final now = DateTime(2026, 12, 31, 23, 0);
      final next = nextFireTime(reminder, now);

      expect(next, DateTime(2027, 1, 1, 0, 0));
    });

    test('ignores enabled/disabled — caller filters that separately', () {
      final reminder = const Reminder(id: 'r1', hour: 20, minute: 0, enabled: false);
      final now = DateTime(2026, 3, 10, 7, 30);
      final next = nextFireTime(reminder, now);

      expect(next, DateTime(2026, 3, 10, 20, 0));
    });
  });

  group('notificationIdFor', () {
    test('is deterministic for the same reminder id', () {
      expect(notificationIdFor('abc-123'), notificationIdFor('abc-123'));
    });

    test('differs for different reminder ids (no trivial collisions)', () {
      expect(notificationIdFor('abc-123'), isNot(notificationIdFor('xyz-789')));
    });

    test('is always a non-negative 31-bit int', () {
      for (final id in ['a', 'reminder-1', 'reminder-2', '', 'z' * 50]) {
        final result = notificationIdFor(id);
        expect(result, greaterThanOrEqualTo(0));
        expect(result, lessThanOrEqualTo(0x7fffffff));
      }
    });
  });
}
