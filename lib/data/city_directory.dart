import 'package:flutter/foundation.dart' show compute;
import 'package:flutter/services.dart' show AssetBundle;

import '../l10n/app_language.dart';
import '../models/prayer_settings.dart';

class _Entry {
  final PrayerCity city;

  /// Folded name first, then folded spellings from other languages.
  final List<String> keys;

  const _Entry(this.city, this.keys);
}

/// Every town above 15,000 people (GeoNames), bundled with the app so that
/// choosing a city needs neither a network request nor location permission.
class CityDirectory {
  final List<_Entry> _entries;
  final Map<String, Map<String, String>> _countries;

  const CityDirectory._(this._entries, this._countries);

  static Future<CityDirectory> load(AssetBundle bundle) async {
    // cache: false — both files are only read once, and the text is far
    // bigger than what's kept from it.
    final cities = await bundle.loadString('assets/geo/cities.tsv', cache: false);
    final countries = await bundle.loadString('assets/geo/countries.tsv', cache: false);
    return compute(_parse, (cities, countries));
  }

  /// Exposed so tests can build a directory without an asset bundle.
  static CityDirectory parse(String cities, String countries) => _parse((cities, countries));

  static CityDirectory _parse((String, String) sources) {
    final cityLines = sources.$1.split('\n');
    final zones = cityLines.first.split('\t');
    final entries = <_Entry>[];
    for (final line in cityLines.skip(1)) {
      if (line.isEmpty) continue;
      final f = line.split('\t');
      entries.add(_Entry(
        PrayerCity(
          name: f[0],
          countryCode: f[1],
          latitude: double.parse(f[2]),
          longitude: double.parse(f[3]),
          timeZone: zones[int.parse(f[4])],
        ),
        [foldForSearch(f[0]), if (f[5].isNotEmpty) ...f[5].split('|')],
      ));
    }

    final countryLines = sources.$2.split('\n');
    final languages = countryLines.first.split('\t').skip(1).toList();
    final countries = <String, Map<String, String>>{};
    for (final line in countryLines.skip(1)) {
      if (line.isEmpty) continue;
      final f = line.split('\t');
      countries[f[0]] = {
        for (var i = 0; i < languages.length; i++) languages[i]: f[i + 1],
      };
    }
    return CityDirectory._(entries, countries);
  }

  int get length => _entries.length;

  Iterable<String> get timeZones => {for (final e in _entries) e.city.timeZone};

  String countryName(String code, AppLanguage lang) =>
      _countries[code]?[lang.code] ?? _countries[code]?['en'] ?? code;

  /// Matches on the start of a name, biggest city first; exact matches go
  /// ahead of longer names ("Roma" before "Roman").
  List<PrayerCity> search(String query, {int limit = 40}) {
    final q = foldForSearch(query);
    if (q.isEmpty) return const [];
    final exact = <PrayerCity>[];
    final partial = <PrayerCity>[];
    for (final e in _entries) {
      if (e.keys.contains(q)) {
        exact.add(e.city);
      } else if (partial.length < limit && e.keys.any((k) => k.startsWith(q))) {
        partial.add(e.city);
      }
    }
    return [...exact, ...partial].take(limit).toList();
  }

  /// The biggest city in a time zone: a fair first guess at where someone is
  /// that doesn't involve asking for their location.
  PrayerCity? largestIn(String timeZone) {
    final zone = _renamedZones[timeZone] ?? timeZone;
    for (final e in _entries) {
      if (e.city.timeZone == zone) return e.city;
    }
    return null;
  }
}

/// Names some devices still report for zones that have since been renamed.
const _renamedZones = {
  'Asia/Calcutta': 'Asia/Kolkata',
  'Asia/Katmandu': 'Asia/Kathmandu',
  'Asia/Rangoon': 'Asia/Yangon',
  'Asia/Saigon': 'Asia/Ho_Chi_Minh',
  'Europe/Kiev': 'Europe/Kyiv',
  'Turkey': 'Europe/Istanbul',
  'Asia/Istanbul': 'Europe/Istanbul',
};

const _folds = {
  'á': 'a', 'à': 'a', 'â': 'a', 'ä': 'a', 'ã': 'a', 'å': 'a', 'ā': 'a', 'ă': 'a', 'ą': 'a', //
  'ç': 'c', 'ć': 'c', 'č': 'c', 'ď': 'd', 'đ': 'd', 'ð': 'd', //
  'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e', 'ē': 'e', 'ė': 'e', 'ę': 'e', 'ě': 'e', //
  'ğ': 'g', 'ģ': 'g', 'ħ': 'h', 'ḩ': 'h', 'ḥ': 'h', //
  'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i', 'ī': 'i', 'į': 'i', 'ı': 'i', //
  'ķ': 'k', 'ł': 'l', 'ľ': 'l', 'ļ': 'l', 'ñ': 'n', 'ń': 'n', 'ň': 'n', 'ņ': 'n', //
  'ó': 'o', 'ò': 'o', 'ô': 'o', 'ö': 'o', 'õ': 'o', 'ō': 'o', 'ő': 'o', 'ø': 'o', //
  'ř': 'r', 'ś': 's', 'š': 's', 'ş': 's', 'ș': 's', 'ṣ': 's', //
  'ť': 't', 'ţ': 't', 'ț': 't', 'ṭ': 't', //
  'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u', 'ū': 'u', 'ů': 'u', 'ű': 'u', 'ų': 'u', //
  'ý': 'y', 'ÿ': 'y', 'ź': 'z', 'ż': 'z', 'ž': 'z', 'ẕ': 'z', //
  'ß': 'ss', 'æ': 'ae', 'œ': 'oe', 'þ': 'th', 'ə': 'a', //
  'أ': 'ا', 'إ': 'ا', 'آ': 'ا', 'ة': 'ه', 'ى': 'ي', 'ـ': '', //
};

final _separators = RegExp("[\\s\\-'’ʿʾ`.]+");

/// Lowercases, drops accents and unifies separators, so "İzmir", "izmir" and
/// "IZMIR" all meet. Must stay in step with fold() in
/// tool/build_geo_assets.py, which prepares the stored keys.
String foldForSearch(String text) {
  final lower = text.replaceAll('İ', 'i').toLowerCase();
  final out = StringBuffer();
  for (final rune in lower.runes) {
    // Combining marks (Latin accents, Arabic vowel signs).
    if (rune >= 0x300 && rune <= 0x36f) continue;
    if (rune >= 0x64b && rune <= 0x65f) continue;
    final char = String.fromCharCode(rune);
    out.write(_folds[char] ?? char);
  }
  return out.toString().replaceAll(_separators, ' ').trim();
}
