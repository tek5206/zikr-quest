import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../data/city_directory.dart';
import '../models/prayer_settings.dart';
import '../services/prayer_time_calculator.dart';
import '../utils/hijri_calendar.dart';
import 'locale_provider.dart';
import 'providers.dart';

/// The clock, so tests can pin the moment.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final cityDirectoryProvider =
    FutureProvider<CityDirectory>((ref) => CityDirectory.load(rootBundle));

class PrayerSettingsNotifier extends StateNotifier<PrayerSettings> {
  PrayerSettingsNotifier(this._ref) : super(_ref.read(dhikrRepositoryProvider).prayerSettings);

  final Ref _ref;

  Future<void> update(PrayerSettings settings) async {
    state = settings;
    await _ref.read(dhikrRepositoryProvider).savePrayerSettings(settings);
  }
}

final prayerSettingsProvider =
    StateNotifierProvider<PrayerSettingsNotifier, PrayerSettings>((ref) {
  return PrayerSettingsNotifier(ref);
});

/// The device's IANA zone name, or null if the platform can't say.
final deviceTimeZoneProvider = FutureProvider<String?>((ref) async {
  try {
    return await FlutterTimezone.getLocalTimezone().timeout(const Duration(seconds: 3));
  } catch (_) {
    return null;
  }
});

/// The chosen city or, until there is one, a guess from the device's time
/// zone. Never asks for location permission.
final prayerCityProvider = FutureProvider<PrayerCity>((ref) async {
  final chosen = ref.watch(prayerSettingsProvider.select((s) => s.city));
  if (chosen != null) return chosen;
  final zone = await ref.watch(deviceTimeZoneProvider.future);
  final directory = await ref.watch(cityDirectoryProvider.future);
  return (zone == null ? null : directory.largestIn(zone)) ?? PrayerCity.makkah;
});

/// [PrayerSettings] with every "automatic" resolved for the current city.
class PrayerConfig {
  final PrayerCity city;

  /// False while [city] is only guessed from the device's time zone.
  final bool cityConfirmed;
  final PrayerMethod method;
  final bool hanafiAsr;
  final PrayerSettings settings;

  const PrayerConfig({
    required this.city,
    required this.cityConfirmed,
    required this.method,
    required this.hanafiAsr,
    required this.settings,
  });

  bool get approximate => isApproximate(method, city);

  bool get diyanetEstimate => isDiyanetEstimate(method, city);

  DailyPrayerTimes timesFor(DateTime day) => calculatePrayerTimes(
        date: day,
        city: city,
        method: method,
        hanafiAsr: hanafiAsr,
        offsets: settings.offsets,
      );

  /// [instant] on the wall clock of [city], which may not be the device's.
  DateTime inCity(DateTime instant) {
    _ensureTimeZones();
    try {
      return tz.TZDateTime.from(instant, tz.getLocation(city.timeZone));
    } on tz.LocationNotFoundException {
      return instant.toLocal();
    }
  }

  PrayerMoment momentAt(DateTime now) =>
      prayerMomentAt(now: now, today: inCity(now), timesFor: timesFor);

  HijriDate? hijriAt(DateTime now) =>
      hijriDateFor(inCity(now), offsetDays: settings.hijriOffset);
}

final prayerConfigProvider = FutureProvider<PrayerConfig>((ref) async {
  final settings = ref.watch(prayerSettingsProvider);
  final language = ref.watch(languageProvider);
  final city = await ref.watch(prayerCityProvider.future);
  return PrayerConfig(
    city: city,
    cityConfirmed: settings.city != null,
    method:
        settings.method ?? automaticMethodFor(city.countryCode, languageCode: language.code),
    hanafiAsr: settings.hanafiAsr ?? automaticHanafiAsrFor(city.countryCode),
    settings: settings,
  );
});

/// Loads the time zone database unless NotificationService already has.
/// Loading it twice would throw away the local zone reminders rely on.
void _ensureTimeZones() {
  if (tz.timeZoneDatabase.locations.isEmpty) tz_data.initializeTimeZones();
}
