// Checks calculated prayer times against timetables published by Diyanet
// (namazvakitleri.diyanet.gov.tr, read on 26 December 2026), plus the rules
// for picking a method and for finding the current and next prayer.

import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'package:zikr_quest/models/prayer_settings.dart';
import 'package:zikr_quest/services/prayer_time_calculator.dart';

PrayerCity _city(String country, double latitude, double longitude, String zone) => PrayerCity(
      name: zone,
      countryCode: country,
      latitude: latitude,
      longitude: longitude,
      timeZone: zone,
    );

final _cities = {
  'london': _city('GB', 51.5074, -0.1278, 'Europe/London'),
  'hague': _city('NL', 52.0767, 4.2986, 'Europe/Amsterdam'),
  'full': _city('CH', 47.61, 8.2, 'Europe/Zurich'),
  'paris': _city('FR', 48.8566, 2.3522, 'Europe/Paris'),
  'aberdeen': _city('GB', 57.1497, -2.0943, 'Europe/London'),
  'hamm': _city('DE', 51.68, 7.82, 'Europe/Berlin'),
  'munich': _city('DE', 48.137, 11.575, 'Europe/Berlin'),
  'berlin': _city('DE', 52.52, 13.405, 'Europe/Berlin'),
  'mauthausen': _city('AT', 48.24, 14.52, 'Europe/Vienna'),
  'munchberg': _city('DE', 50.19, 11.79, 'Europe/Berlin'),
  'rome': _city('IT', 41.9, 12.49, 'Europe/Rome'),
  'londonOntario': _city('CA', 42.98, -81.25, 'America/Toronto'),
  'anaheim': _city('US', 33.836, -117.914, 'America/Los_Angeles'),
  'stockton': _city('US', 37.958, -121.291, 'America/Los_Angeles'),
  'istanbul': _city('TR', 41.0082, 28.9784, 'Europe/Istanbul'),
  'akyazi': _city('TR', 40.685, 30.622, 'Europe/Istanbul'),
  'hazro': _city('TR', 38.2525, 40.7797, 'Europe/Istanbul'),
};

/// City, date, then Fajr, sunrise, Dhuhr, Asr, Maghrib and Isha as published.
const _diyanet = '''
london 2027-01-21 05:55 07:47 12:17 14:12 16:36 18:15
london 2027-02-21 05:12 06:57 12:19 14:56 17:32 19:03
london 2027-03-21 04:08 05:55 12:13 15:30 18:20 19:53
london 2027-04-21 03:39 05:46 13:04 16:57 20:12 22:01
london 2027-05-01 03:30 05:26 13:03 17:04 20:29 22:14
london 2027-05-21 03:16 04:54 13:02 17:16 21:00 22:27
london 2027-06-21 03:08 04:36 13:07 17:29 21:28 22:47
london 2027-07-21 03:24 05:01 13:12 17:27 21:13 22:39
london 2027-08-21 03:43 05:48 13:09 17:03 20:20 22:10
london 2027-09-21 04:50 06:37 12:59 16:18 19:11 20:44
london 2027-10-21 05:42 07:27 12:50 15:28 18:04 19:35
london 2027-11-21 05:29 07:21 11:51 13:48 16:12 17:50
london 2026-12-26 06:01 07:59 12:06 13:44 16:03 17:47
hague 2026-06-21 03:48 05:15 13:50 18:13 22:14 23:31
full 2026-06-21 03:35 05:22 13:34 17:48 21:35 23:11
full 2026-07-06 03:42 05:30 13:37 17:49 21:34 23:04
full 2026-10-28 05:21 06:58 12:16 14:54 17:25 18:49
paris 2026-12-11 06:38 08:27 12:49 14:40 17:01 18:37
aberdeen 2026-12-26 06:20 08:41 12:14 13:23 15:37 17:42
hamm 2026-06-21 03:36 05:03 13:36 17:58 21:58 23:16
munich 2026-06-21 03:27 05:06 13:20 17:35 21:24 22:53
berlin 2026-06-21 03:10 04:36 13:13 17:37 21:40 22:57
mauthausen 2026-06-21 03:17 04:54 13:09 17:24 21:13 22:40
munchberg 2026-06-21 03:28 04:56 13:20 17:39 21:34 22:52
rome 2026-10-25 05:00 06:27 11:59 14:52 17:22 18:37
londonOntario 2026-12-25 06:12 07:47 12:30 14:42 17:02 18:26
anaheim 2026-06-21 03:57 05:34 12:58 16:42 20:13 21:36
stockton 2026-06-21 03:47 05:36 13:12 17:05 20:38 22:11
stockton 2026-12-12 05:37 07:04 12:04 14:32 16:53 18:10
istanbul 2026-12-26 06:48 08:21 13:09 15:28 17:48 19:15
akyazi 2026-06-21 03:20 05:20 13:04 17:04 20:39 22:29
hazro 2026-06-21 02:57 04:47 12:24 16:18 19:51 21:32
''';

int _minuteOfDay(DateTime utc, PrayerCity city) {
  final local = tz.TZDateTime.from(utc, tz.getLocation(city.timeZone));
  return local.hour * 60 + local.minute;
}

int _parse(String hhmm) => int.parse(hhmm.substring(0, 2)) * 60 + int.parse(hhmm.substring(3));

void main() {
  setUpAll(tz_data.initializeTimeZones);

  group('against Diyanet timetables', () {
    for (final row in _diyanet.trim().split('\n')) {
      final f = row.split(' ');
      test('${f[0]} ${f[1]}', () {
        final city = _cities[f[0]]!;
        final times = calculatePrayerTimes(
          date: DateTime.parse(f[1]),
          city: city,
          method: PrayerMethod.diyanet,
        );
        for (final slot in PrayerSlot.values) {
          final difference = _minuteOfDay(times[slot], city) - _parse(f[2 + slot.index]);
          final estimated = isDiyanetEstimate(PrayerMethod.diyanet, city) &&
              (slot == PrayerSlot.fajr || slot == PrayerSlot.isha);
          expect(difference.abs(), lessThanOrEqualTo(estimated ? 8 : 2),
              reason: '${slot.name} is off by $difference min');
        }
      });
    }
  });

  test('every method gives ordered times in every kind of place, all year', () {
    final places = [
      ..._cities.values,
      PrayerCity.makkah,
      _city('ID', -6.2, 106.8, 'Asia/Jakarta'),
      _city('CL', -53.16, -70.91, 'America/Punta_Arenas'),
      _city('NO', 69.65, 18.96, 'Europe/Oslo'),
    ];
    for (final city in places) {
      for (final method in PrayerMethod.values) {
        for (var day = 1; day <= 365; day += 6) {
          final times = calculatePrayerTimes(
            date: DateTime.utc(2027, 1, day),
            city: city,
            method: method,
          );
          for (var i = 1; i < PrayerSlot.values.length; i++) {
            expect(
              times[PrayerSlot.values[i]].isAfter(times[PrayerSlot.values[i - 1]]),
              isTrue,
              reason: '${city.timeZone} ${method.code} day $day: ${times.times}',
            );
          }
        }
      }
    }
  });

  test('Malaysia uses 18° for Fajr, unlike Singapore next door', () {
    final kualaLumpur = _city('MY', 3.139, 101.687, 'Asia/Kuala_Lumpur');
    final date = DateTime.utc(2027, 3, 21);
    DateTime fajr(PrayerMethod m) =>
        calculatePrayerTimes(date: date, city: kualaLumpur, method: m)[PrayerSlot.fajr];
    // The change moved Subuh by about 8 minutes.
    final difference =
        fajr(PrayerMethod.malaysia).difference(fajr(PrayerMethod.singapore)).inMinutes;
    expect(difference, inInclusiveRange(7, 9));
  });

  test('Umm al-Qura Isha is 90 minutes after Maghrib, 120 in Ramadan', () {
    int gap(DateTime date) {
      final t = calculatePrayerTimes(
          date: date, city: PrayerCity.makkah, method: PrayerMethod.ummAlQura);
      return t[PrayerSlot.isha].difference(t[PrayerSlot.maghrib]).inMinutes;
    }

    expect(gap(DateTime.utc(2027, 1, 20)), inInclusiveRange(89, 91));
    expect(gap(DateTime.utc(2027, 2, 21)), inInclusiveRange(119, 121)); // 14 Ramadan
  });

  test('Hanafi Asr is later and offsets move only their own entry', () {
    final city = _cities['istanbul']!;
    final date = DateTime.utc(2026, 12, 26);
    final plain = calculatePrayerTimes(date: date, city: city, method: PrayerMethod.diyanet);
    final changed = calculatePrayerTimes(
      date: date,
      city: city,
      method: PrayerMethod.diyanet,
      hanafiAsr: true,
      offsets: const {PrayerSlot.isha: -3},
    );
    expect(changed[PrayerSlot.asr].isAfter(plain[PrayerSlot.asr]), isTrue);
    expect(plain[PrayerSlot.isha].difference(changed[PrayerSlot.isha]).inMinutes, 3);
    expect(changed[PrayerSlot.maghrib], plain[PrayerSlot.maghrib]);
  });

  test('automatic method follows the country, and Turkish speakers abroad get Diyanet', () {
    expect(automaticMethodFor('TR'), PrayerMethod.diyanet);
    expect(automaticMethodFor('GB'), PrayerMethod.moonsightingCommittee);
    expect(automaticMethodFor('GB', languageCode: 'tr'), PrayerMethod.diyanet);
    expect(automaticMethodFor('SA', languageCode: 'tr'), PrayerMethod.ummAlQura);
    expect(automaticMethodFor('ZZ'), PrayerMethod.muslimWorldLeague);
    expect(automaticHanafiAsrFor('PK'), isTrue);
    expect(automaticHanafiAsrFor('TR'), isFalse);
  });

  group('prayerMomentAt', () {
    final city = _cities['istanbul']!; // UTC+3 all year
    PrayerMoment at(DateTime now) => prayerMomentAt(
          now: now,
          today: now.add(const Duration(hours: 3)),
          timesFor: (day) =>
              calculatePrayerTimes(date: day, city: city, method: PrayerMethod.diyanet),
        );

    test('between Dhuhr and Asr', () {
      final m = at(DateTime.utc(2026, 12, 26, 12)); // 15:00 local
      expect(m.current, PrayerSlot.dhuhr);
      expect(m.next, PrayerSlot.asr);
      expect(m.minutesLeft, inInclusiveRange(27, 29));
      expect(m.progress, inInclusiveRange(0.7, 0.9));
    });

    test('after Isha the next is tomorrow\'s Fajr', () {
      final m = at(DateTime.utc(2026, 12, 26, 20)); // 23:00 local
      expect(m.current, PrayerSlot.isha);
      expect(m.next, PrayerSlot.fajr);
      expect(m.nextStart.isAfter(m.today[PrayerSlot.isha]), isTrue);
    });

    test('just past midnight it is still last night\'s Isha', () {
      final m = at(DateTime.utc(2026, 12, 26, 21, 30)); // 00:30 on the 27th
      expect(m.today.date, DateTime.utc(2026, 12, 27));
      expect(m.current, PrayerSlot.isha);
      expect(m.next, PrayerSlot.fajr);
      expect(m.nextStart, m.today[PrayerSlot.fajr]);
    });

    test('an entry becomes current the moment it starts', () {
      final asr = calculatePrayerTimes(
        date: DateTime.utc(2026, 12, 26),
        city: city,
        method: PrayerMethod.diyanet,
      )[PrayerSlot.asr];
      expect(at(asr).current, PrayerSlot.asr);
      expect(at(asr.subtract(const Duration(seconds: 1))).minutesLeft, 1);
    });
  });
}
