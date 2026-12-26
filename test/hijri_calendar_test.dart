import 'package:flutter_test/flutter_test.dart';

import 'package:zikr_quest/utils/hijri_calendar.dart';

void main() {
  test('matches the Hijri dates in Diyanet\'s published timetable', () {
    const published = {
      '2026-06-21': HijriDate(1448, 1, 6),
      '2026-12-26': HijriDate(1448, 7, 17),
      '2027-01-08': HijriDate(1448, 7, 30),
      '2027-01-09': HijriDate(1448, 8, 1),
      '2027-02-21': HijriDate(1448, 9, 14),
      '2027-03-21': HijriDate(1448, 10, 13),
      '2027-04-08': HijriDate(1448, 11, 1),
      '2027-05-07': HijriDate(1448, 12, 1),
      '2027-06-21': HijriDate(1449, 1, 16),
      '2027-07-21': HijriDate(1449, 2, 17),
      '2027-08-21': HijriDate(1449, 3, 19),
      '2027-09-21': HijriDate(1449, 4, 20),
      '2027-10-21': HijriDate(1449, 5, 21),
      '2027-11-21': HijriDate(1449, 6, 22),
      '2027-12-21': HijriDate(1449, 7, 23),
    };
    published.forEach((day, hijri) {
      expect(hijriDateFor(DateTime.parse(day)), hijri, reason: day);
    });
  });

  test('the correction moves by whole days, across month ends', () {
    expect(hijriDateFor(DateTime(2027, 1, 8), offsetDays: 1), const HijriDate(1448, 8, 1));
    expect(hijriDateFor(DateTime(2027, 1, 9), offsetDays: -1), const HijriDate(1448, 7, 30));
  });

  test('the table ends where the published calendar does', () {
    expect(hijriDateFor(DateTime(2077, 11, 16)), const HijriDate(1500, 12, 30));
    expect(hijriDateFor(DateTime(2077, 11, 17)), isNull);
    expect(hijriDateFor(DateTime(2023, 7, 18)), isNull);
  });
}
