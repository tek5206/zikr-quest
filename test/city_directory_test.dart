import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'package:zikr_quest/data/city_directory.dart';
import 'package:zikr_quest/l10n/app_language.dart';
import 'package:zikr_quest/models/prayer_settings.dart';

void main() {
  late CityDirectory cities;

  setUpAll(() {
    tz_data.initializeTimeZones();
    cities = CityDirectory.parse(
      File('assets/geo/cities.tsv').readAsStringSync(),
      File('assets/geo/countries.tsv').readAsStringSync(),
    );
  });

  test('every city\'s time zone is one the timezone package knows', () {
    final known = tz.timeZoneDatabase.locations.keys.toSet();
    expect(cities.timeZones.where((z) => !known.contains(z)), isEmpty);
    expect(cities.length, greaterThan(30000));
  });

  test('finds cities by their name in other languages and scripts', () {
    for (final query in ['London', 'Londra', 'LONDRES', 'لندن', 'লন্ডন', 'लंदन']) {
      final hit = cities.search(query).first;
      expect((hit.name, hit.countryCode), ('London', 'GB'), reason: query);
    }
  });

  test('ignores accents, dotted capitals and case', () {
    for (final query in ['İstanbul', 'istanbul', 'ISTANBUL']) {
      expect(cities.search(query).first.name, 'Istanbul', reason: query);
    }
    expect(cities.search('şanlıurfa').first.countryCode, 'TR');
    expect(cities.search('munchen').first.name, 'Munich');
    expect(cities.search('köln').first.name, 'Köln');
  });

  test('an empty or unknown search finds nothing', () {
    expect(cities.search('  '), isEmpty);
    expect(cities.search('xqzxqz'), isEmpty);
  });

  test('guesses the largest city of a time zone, old zone names included', () {
    expect(cities.largestIn('Europe/London')?.name, 'London');
    expect(cities.largestIn('Europe/Istanbul')?.name, 'Istanbul');
    expect(cities.largestIn('Asia/Calcutta')?.countryCode, 'IN');
    expect(cities.largestIn('Nowhere/Else'), isNull);
  });

  test('country names follow the UI language', () {
    expect(cities.countryName('DE', AppLanguage.tr), 'Almanya');
    expect(cities.countryName('DE', AppLanguage.de), 'Deutschland');
    expect(cities.countryName('ZZ', AppLanguage.tr), 'ZZ');
  });

  group('PrayerSettings storage', () {
    test('survives a round trip', () {
      final saved = const PrayerSettings()
          .withCity(PrayerCity.makkah)
          .withMethod(PrayerMethod.malaysia)
          .withHanafiAsr(true)
          .withOffset(PrayerSlot.isha, -4)
          .withHijriOffset(1);
      final loaded = PrayerSettings.fromMap(saved.toMap());
      expect(loaded.toMap(), saved.toMap());
      expect(loaded.withMethod(null).method, isNull);
    });

    test('broken values fall back to automatic', () {
      final loaded = PrayerSettings.fromMap(const {
        'city': {'name': 'Nowhere'},
        'method': 'gone',
        'offsets': {'isha': 900, 'fajr': 'x'},
        'hijriOffset': 9,
      });
      expect(loaded.city, isNull);
      expect(loaded.method, isNull);
      expect(loaded.offsets, {PrayerSlot.isha: PrayerSettings.maxOffsetMinutes});
      expect(loaded.hijriOffset, PrayerSettings.maxHijriOffset);
    });
  });
}
