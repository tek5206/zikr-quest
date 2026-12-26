/// The six daily entries every timetable lists, in order. Sunrise isn't a
/// prayer, but it ends Fajr, so it belongs in the row.
enum PrayerSlot {
  fajr,
  sunrise,
  dhuhr,
  asr,
  maghrib,
  isha;

  String get labelKey => 'prayerSlot_$name';
}

/// A calculation authority. [code] is what gets persisted, so it must never
/// change once released.
enum PrayerMethod {
  diyanet('diyanet', 'Diyanet', '18° / 17°'),
  muslimWorldLeague('mwl', 'Muslim World League', '18° / 17°'),
  moonsightingCommittee('moonsighting', 'Moonsighting Committee', '18° / 18°'),
  northAmerica('isna', 'ISNA (North America)', '15° / 15°'),
  ummAlQura('ummalqura', 'Umm al-Qura (Makkah)', '18.5° / +90'),
  egyptian('egyptian', 'Egyptian General Authority', '19.5° / 17.5°'),
  karachi('karachi', 'University of Karachi', '18° / 18°'),
  malaysia('jakim', 'JAKIM (Malaysia)', '18° / 18°'),
  indonesia('kemenag', 'Kemenag (Indonesia)', '20° / 18°'),
  singapore('muis', 'MUIS (Singapore)', '20° / 18°'),
  dubai('dubai', 'Dubai', '18.2° / 18.2°'),
  kuwait('kuwait', 'Kuwait', '18° / 17.5°'),
  qatar('qatar', 'Qatar', '18° / +90'),
  jordan('jordan', 'Jordan', '18° / 18°'),
  morocco('morocco', 'Morocco', '19° / 17°'),
  algeria('algeria', 'Algeria', '18° / 17°'),
  tunisia('tunisia', 'Tunisia', '18° / 18°'),
  france('uoif', 'Musulmans de France (UOIF)', '12° / 12°'),
  portugal('portugal', 'Lisboa (Portugal)', '18° / +77'),
  russia('russia', 'Russia', '16° / 15°'),
  tehran('tehran', 'Tehran', '17.7° / 14°'),
  jafari('jafari', 'Jafari (Qum)', '16° / 14°');

  final String code;

  /// Proper names, so they read the same in every UI language.
  final String title;

  /// Fajr / Isha angle, or minutes after Maghrib where Isha is an interval.
  final String angles;

  const PrayerMethod(this.code, this.title, this.angles);

  static PrayerMethod? fromCode(String? code) {
    for (final m in values) {
      if (m.code == code) return m;
    }
    return null;
  }
}

/// A place prayer times can be calculated for.
class PrayerCity {
  final String name;
  final String countryCode;
  final double latitude;
  final double longitude;
  final String timeZone;

  const PrayerCity({
    required this.name,
    required this.countryCode,
    required this.latitude,
    required this.longitude,
    required this.timeZone,
  });

  /// Used until the user (or the device's time zone) says otherwise.
  static const makkah = PrayerCity(
    name: 'Makkah',
    countryCode: 'SA',
    latitude: 21.427,
    longitude: 39.826,
    timeZone: 'Asia/Riyadh',
  );

  Map<String, dynamic> toMap() => {
        'name': name,
        'countryCode': countryCode,
        'latitude': latitude,
        'longitude': longitude,
        'timeZone': timeZone,
      };

  /// Null for anything incomplete, so one bad stored value falls back to the
  /// guessed city instead of breaking the home screen.
  static PrayerCity? fromMap(Object? raw) {
    if (raw is! Map) return null;
    final name = raw['name'];
    final countryCode = raw['countryCode'];
    final latitude = raw['latitude'];
    final longitude = raw['longitude'];
    final timeZone = raw['timeZone'];
    if (name is! String ||
        countryCode is! String ||
        latitude is! num ||
        longitude is! num ||
        timeZone is! String) {
      return null;
    }
    return PrayerCity(
      name: name,
      countryCode: countryCode,
      latitude: latitude.toDouble(),
      longitude: longitude.toDouble(),
      timeZone: timeZone,
    );
  }
}

/// Everything the user can choose about prayer times. Null means "automatic".
class PrayerSettings {
  final PrayerCity? city;
  final PrayerMethod? method;
  final bool? hanafiAsr;

  /// Minutes added to (or taken from) single entries, to match a mosque.
  final Map<PrayerSlot, int> offsets;

  /// Days added to the Umm al-Qura date, for places that go by sighting.
  final int hijriOffset;

  static const maxOffsetMinutes = 30;
  static const maxHijriOffset = 2;

  const PrayerSettings({
    this.city,
    this.method,
    this.hanafiAsr,
    this.offsets = const {},
    this.hijriOffset = 0,
  });

  PrayerSettings withCity(PrayerCity city) => _copy(city: city);

  PrayerSettings withMethod(PrayerMethod? method) => PrayerSettings(
        city: city,
        method: method,
        hanafiAsr: hanafiAsr,
        offsets: offsets,
        hijriOffset: hijriOffset,
      );

  PrayerSettings withHanafiAsr(bool? hanafiAsr) => PrayerSettings(
        city: city,
        method: method,
        hanafiAsr: hanafiAsr,
        offsets: offsets,
        hijriOffset: hijriOffset,
      );

  PrayerSettings withOffset(PrayerSlot slot, int minutes) => _copy(offsets: {
        ...offsets,
        slot: minutes.clamp(-maxOffsetMinutes, maxOffsetMinutes).toInt(),
      });

  PrayerSettings withHijriOffset(int days) =>
      _copy(hijriOffset: days.clamp(-maxHijriOffset, maxHijriOffset).toInt());

  PrayerSettings _copy({
    PrayerCity? city,
    Map<PrayerSlot, int>? offsets,
    int? hijriOffset,
  }) =>
      PrayerSettings(
        city: city ?? this.city,
        method: method,
        hanafiAsr: hanafiAsr,
        offsets: offsets ?? this.offsets,
        hijriOffset: hijriOffset ?? this.hijriOffset,
      );

  Map<String, dynamic> toMap() => {
        'city': city?.toMap(),
        'method': method?.code,
        'hanafiAsr': hanafiAsr,
        'offsets': {
          for (final e in offsets.entries)
            if (e.value != 0) e.key.name: e.value,
        },
        'hijriOffset': hijriOffset,
      };

  factory PrayerSettings.fromMap(Map raw) {
    final rawOffsets = raw['offsets'];
    final hanafi = raw['hanafiAsr'];
    final hijri = raw['hijriOffset'];
    final method = raw['method'];
    var settings = PrayerSettings(
      city: PrayerCity.fromMap(raw['city']),
      method: PrayerMethod.fromCode(method is String ? method : null),
      hanafiAsr: hanafi is bool ? hanafi : null,
    ).withHijriOffset(hijri is int ? hijri : 0);
    if (rawOffsets is Map) {
      for (final slot in PrayerSlot.values) {
        final value = rawOffsets[slot.name];
        if (value is int) settings = settings.withOffset(slot, value);
      }
    }
    return settings;
  }
}
