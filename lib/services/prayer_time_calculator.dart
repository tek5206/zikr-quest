/// Turns a place, a date and a calculation method into prayer times. Pure
/// Dart: no plugins, no network and no clock, so all of it is unit tested
/// against published timetables (test/prayer_time_calculator_test.dart).
library;

import 'package:adhan_dart/adhan_dart.dart' as adhan;

import '../models/prayer_settings.dart';
import '../utils/hijri_calendar.dart';

/// The method a country's own mosques generally follow.
const _methodByCountry = <String, PrayerMethod>{
  'TR': PrayerMethod.diyanet,
  'CY': PrayerMethod.diyanet,
  'GB': PrayerMethod.moonsightingCommittee,
  'IE': PrayerMethod.moonsightingCommittee,
  'IM': PrayerMethod.moonsightingCommittee,
  'JE': PrayerMethod.moonsightingCommittee,
  'GG': PrayerMethod.moonsightingCommittee,
  'US': PrayerMethod.moonsightingCommittee,
  'CA': PrayerMethod.moonsightingCommittee,
  'SA': PrayerMethod.ummAlQura,
  'YE': PrayerMethod.ummAlQura,
  'BH': PrayerMethod.ummAlQura,
  'EG': PrayerMethod.egyptian,
  'SD': PrayerMethod.egyptian,
  'LY': PrayerMethod.egyptian,
  'SY': PrayerMethod.egyptian,
  'LB': PrayerMethod.egyptian,
  'IQ': PrayerMethod.egyptian,
  'PS': PrayerMethod.egyptian,
  'IL': PrayerMethod.egyptian,
  'JO': PrayerMethod.jordan,
  'PK': PrayerMethod.karachi,
  'IN': PrayerMethod.karachi,
  'BD': PrayerMethod.karachi,
  'AF': PrayerMethod.karachi,
  'MY': PrayerMethod.malaysia,
  'ID': PrayerMethod.indonesia,
  'SG': PrayerMethod.singapore,
  'BN': PrayerMethod.singapore,
  'AE': PrayerMethod.dubai,
  'KW': PrayerMethod.kuwait,
  'QA': PrayerMethod.qatar,
  'MA': PrayerMethod.morocco,
  'EH': PrayerMethod.morocco,
  'DZ': PrayerMethod.algeria,
  'TN': PrayerMethod.tunisia,
  'PT': PrayerMethod.portugal,
  'RU': PrayerMethod.russia,
  'IR': PrayerMethod.tehran,
};

const _hanafiAsrCountries = {'PK', 'IN', 'BD', 'AF'};

/// Where Diyanet's published tables put Isha at 16° instead of 17°. Checked
/// against its tables for GB, NL, DE, FR, CH, AT, IT, US and CA; the
/// remaining western and northern European countries are assumed to match.
const _diyanetWestCountries = {
  'GB', 'IE', 'IM', 'JE', 'GG', 'FR', 'MC', 'BE', 'NL', 'LU', 'DE', 'CH', //
  'LI', 'AT', 'IT', 'SM', 'VA', 'MT', 'ES', 'AD', 'GI', 'PT', 'DK', 'NO', //
  'SE', 'FI', 'IS', 'FO', 'AX', 'US', 'CA', //
};

/// North of 45° Diyanet estimates Fajr and Isha when twilight lasts too long.
/// It publishes the results, not the formula, so these two shares of the
/// night (sunset to sunrise) are fitted to its 2026–27 tables for eleven
/// cities. They land within 8 minutes, usually within 4 — close, but not
/// official, which is why the UI labels such times as approximate.
const _diyanetFajrNightShare = 0.221;
const _diyanetIshaNightShare = 0.197;
const _diyanetEstimateLatitude = 45;

/// Minutes Diyanet moves sunrise earlier and Maghrib later (temkin).
const _diyanetTemkin = Duration(minutes: 7);

/// The method used when the user hasn't picked one.
///
/// Turkish speakers in western Europe and North America get Diyanet, because
/// the Turkish mosques there follow its timetable rather than the local one.
PrayerMethod automaticMethodFor(String countryCode, {String? languageCode}) {
  if (languageCode == 'tr' && _diyanetWestCountries.contains(countryCode)) {
    return PrayerMethod.diyanet;
  }
  return _methodByCountry[countryCode] ?? PrayerMethod.muslimWorldLeague;
}

bool automaticHanafiAsrFor(String countryCode) => _hanafiAsrCountries.contains(countryCode);

/// Whether Diyanet's Fajr and Isha are estimated at [city] (see
/// [_diyanetFajrNightShare]).
bool isDiyanetEstimate(PrayerMethod method, PrayerCity city) =>
    method == PrayerMethod.diyanet && city.latitude >= _diyanetEstimateLatitude;

/// Whether the UI should call the times approximate: a Diyanet estimate, or
/// a place so far north or south that some of the day's signs never appear.
bool isApproximate(PrayerMethod method, PrayerCity city) =>
    isDiyanetEstimate(method, city) || city.latitude.abs() >= 65;

/// One day's times, as UTC instants.
class DailyPrayerTimes {
  /// The calendar day in the city itself (UTC midnight, date fields only).
  final DateTime date;
  final Map<PrayerSlot, DateTime> times;

  const DailyPrayerTimes({required this.date, required this.times});

  DateTime operator [](PrayerSlot slot) => times[slot]!;
}

DailyPrayerTimes calculatePrayerTimes({
  required DateTime date,
  required PrayerCity city,
  required PrayerMethod method,
  bool hanafiAsr = false,
  Map<PrayerSlot, int> offsets = const {},
}) {
  final day = DateTime.utc(date.year, date.month, date.day);
  final coordinates = adhan.Coordinates(city.latitude, city.longitude);
  final params = _parametersFor(method)
    ..madhab = hanafiAsr ? adhan.Madhab.hanafi : adhan.Madhab.shafi
    // Both default to doing nothing useful in the package: without a rule
    // London's June Fajr and Isha both come out at 01:02, and inside the
    // polar circle there would be no usable times at all.
    ..highLatitudeRule = city.latitude.abs() > 48
        ? adhan.HighLatitudeRule.seventhOfTheNight
        : adhan.HighLatitudeRule.middleOfTheNight
    ..polarCircleResolution = adhan.PolarCircleResolution.aqrabBalad;

  if (method == PrayerMethod.diyanet) {
    params.highLatitudeRule = adhan.HighLatitudeRule.middleOfTheNight;
    if (_diyanetWestCountries.contains(city.countryCode)) params.ishaAngle = 16;
  }
  // Umm al-Qura moves Isha from 90 to 120 minutes after Maghrib in Ramadan.
  if (method == PrayerMethod.ummAlQura && hijriDateFor(day)?.month == 9) {
    params.ishaInterval = 120;
  }

  final raw = adhan.PrayerTimes(
    date: day,
    coordinates: coordinates,
    calculationParameters: params,
  );
  var fajr = raw.fajr;
  var asr = raw.asr;
  var isha = raw.isha;

  // In the weeks around the polar night the sun stays too low for the Asr
  // shadow to exist, and the package answers with a time before Dhuhr.
  if (!asr.isAfter(raw.dhuhr) || !asr.isBefore(raw.maghrib)) {
    asr = _floorToMinute(raw.dhuhr.add(raw.maghrib.difference(raw.dhuhr) * 0.5));
  }

  if (isDiyanetEstimate(method, city)) {
    final sunrise = raw.sunrise.add(_diyanetTemkin);
    final sunset = raw.maghrib.subtract(_diyanetTemkin);
    final night = const Duration(days: 1) - sunset.difference(sunrise);
    final earliestFajr = _floorToMinute(sunrise.subtract(night * _diyanetFajrNightShare));
    final latestIsha = _floorToMinute(sunset.add(night * _diyanetIshaNightShare));
    if (fajr.isBefore(earliestFajr)) fajr = earliestFajr;
    if (isha.isAfter(latestIsha)) isha = latestIsha;
  }

  // Next to the midnight sun the night lasts minutes, less than the fixed
  // minutes some methods add around sunrise and Maghrib. Keep the order.
  const minute = Duration(minutes: 1);
  if (!fajr.isBefore(raw.sunrise)) fajr = raw.sunrise.subtract(minute);
  if (!isha.isAfter(raw.maghrib)) isha = raw.maghrib.add(minute);

  DateTime adjusted(PrayerSlot slot, DateTime time) =>
      time.toUtc().add(Duration(minutes: offsets[slot] ?? 0));

  return DailyPrayerTimes(date: day, times: {
    PrayerSlot.fajr: adjusted(PrayerSlot.fajr, fajr),
    PrayerSlot.sunrise: adjusted(PrayerSlot.sunrise, raw.sunrise),
    PrayerSlot.dhuhr: adjusted(PrayerSlot.dhuhr, raw.dhuhr),
    PrayerSlot.asr: adjusted(PrayerSlot.asr, asr),
    PrayerSlot.maghrib: adjusted(PrayerSlot.maghrib, raw.maghrib),
    PrayerSlot.isha: adjusted(PrayerSlot.isha, isha),
  });
}

DateTime _floorToMinute(DateTime t) =>
    DateTime.utc(t.year, t.month, t.day, t.hour, t.minute);

adhan.CalculationParameters _parametersFor(PrayerMethod method) => switch (method) {
      PrayerMethod.diyanet => adhan.CalculationMethodParameters.turkiye(),
      PrayerMethod.muslimWorldLeague =>
        adhan.CalculationMethodParameters.muslimWorldLeague(),
      PrayerMethod.moonsightingCommittee =>
        adhan.CalculationMethodParameters.moonsightingCommittee(),
      PrayerMethod.northAmerica => adhan.CalculationMethodParameters.northAmerica(),
      PrayerMethod.ummAlQura => adhan.CalculationMethodParameters.ummAlQura(),
      PrayerMethod.egyptian => adhan.CalculationMethodParameters.egyptian(),
      PrayerMethod.karachi => adhan.CalculationMethodParameters.karachi(),
      // Malaysia moved Fajr from 20° to 18° in 2019–20; the package (and the
      // Aladhan API) still only offer the shared 20° south-east Asian preset.
      PrayerMethod.malaysia => adhan.CalculationMethodParameters.singapore()..fajrAngle = 18,
      PrayerMethod.indonesia => adhan.CalculationMethodParameters.indonesian(),
      PrayerMethod.singapore => adhan.CalculationMethodParameters.singapore(),
      PrayerMethod.dubai => adhan.CalculationMethodParameters.dubai(),
      PrayerMethod.kuwait => adhan.CalculationMethodParameters.kuwait(),
      PrayerMethod.qatar => adhan.CalculationMethodParameters.qatar(),
      PrayerMethod.jordan => adhan.CalculationMethodParameters.jordan(),
      PrayerMethod.morocco => adhan.CalculationMethodParameters.morocco(),
      PrayerMethod.algeria => adhan.CalculationMethodParameters.algerian(),
      PrayerMethod.tunisia => adhan.CalculationMethodParameters.tunisia(),
      PrayerMethod.france => adhan.CalculationMethodParameters.france(),
      PrayerMethod.portugal => adhan.CalculationMethodParameters.portugal(),
      PrayerMethod.russia => adhan.CalculationMethodParameters.russia(),
      PrayerMethod.tehran => adhan.CalculationMethodParameters.tehran(),
      PrayerMethod.jafari => adhan.CalculationMethodParameters.jafari(),
    };

/// Where a moment falls in the prayer day: which entry has begun, which one
/// comes next, and how far along the gap between them is.
class PrayerMoment {
  final DailyPrayerTimes today;
  final PrayerSlot current;
  final DateTime currentStart;
  final PrayerSlot next;
  final DateTime nextStart;
  final DateTime now;

  const PrayerMoment({
    required this.today,
    required this.current,
    required this.currentStart,
    required this.next,
    required this.nextStart,
    required this.now,
  });

  /// Rounded up, so the last minute reads "1" rather than "0".
  int get minutesLeft => (nextStart.difference(now).inSeconds / 60).ceil();

  double get progress {
    final total = nextStart.difference(currentStart).inSeconds;
    if (total <= 0) return 0;
    return (now.difference(currentStart).inSeconds / total).clamp(0.0, 1.0).toDouble();
  }
}

/// [today] is the calendar day in the city at [now].
///
/// Looks at yesterday and tomorrow too: after Isha the next entry is
/// tomorrow's Fajr, and just past midnight the current one is still
/// yesterday's Isha.
PrayerMoment prayerMomentAt({
  required DateTime now,
  required DateTime today,
  required DailyPrayerTimes Function(DateTime day) timesFor,
}) {
  final days = [
    for (final offset in const [-1, 0, 1])
      timesFor(DateTime.utc(today.year, today.month, today.day + offset)),
  ];
  final entries = [
    for (final day in days)
      for (final slot in PrayerSlot.values) (slot: slot, time: day[slot]),
  ]..sort((a, b) => a.time.compareTo(b.time));

  var index = entries.lastIndexWhere((e) => !e.time.isAfter(now));
  index = index.clamp(0, entries.length - 2).toInt();
  return PrayerMoment(
    today: days[1],
    current: entries[index].slot,
    currentStart: entries[index].time,
    next: entries[index + 1].slot,
    nextStart: entries[index + 1].time,
    now: now,
  );
}
