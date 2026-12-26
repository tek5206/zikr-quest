/// The Umm al-Qura calendar, as a table of month lengths — the calendar is
/// published, not computed, so a table is the only way to match it exactly.
///
/// Covers 1445–1500 AH (19 July 2023 – 16 November 2077). It matches the
/// Hijri dates in Diyanet's published 2027 timetable as well (see the tests).
/// Places that start months by sighting can be a day or two off, which is
/// what the user's Hijri correction is for.
library;

class HijriDate {
  final int year;

  /// 1 = Muharram … 9 = Ramadan … 12 = Dhu al-Hijjah.
  final int month;
  final int day;

  const HijriDate(this.year, this.month, this.day);

  String get monthKey => 'hijriMonth_$month';

  @override
  bool operator ==(Object other) =>
      other is HijriDate && other.year == year && other.month == month && other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => '$day/$month/$year AH';
}

const _firstYear = 1445;
final _epoch = DateTime.utc(2023, 7, 19);

/// One entry per year; bit n set means month n+1 has 30 days, otherwise 29.
const _longMonths = <int>[
  0x92e, 0x26e, 0x55d, 0xada, 0x6d4, 0x6a5, 0xb27, 0xa4d, //
  0x4ad, 0x56d, 0xb5a, 0x754, 0xf49, 0xe92, 0xd26, 0xa56, //
  0x356, 0x6b5, 0xbaa, 0xb92, 0xb25, 0x68b, 0xa9b, 0x55a, //
  0xada, 0x5b4, 0xda9, 0xb52, 0xa9a, 0x536, 0x276, 0x575, //
  0xaf2, 0x6d4, 0x6a9, 0x555, 0x2ad, 0x4bd, 0x9ba, 0x574, //
  0xb69, 0xb52, 0xa95, 0x52d, 0xa5d, 0x4da, 0xad9, 0x6b2, //
  0xe95, 0xe2a, 0xc96, 0x92e, 0xaad, 0x56a, 0xd65, 0xd4a, //
];

/// The Hijri date of a calendar day (only [date]'s year, month and day are
/// read), or null outside the table.
HijriDate? hijriDateFor(DateTime date, {int offsetDays = 0}) {
  var days =
      DateTime.utc(date.year, date.month, date.day + offsetDays).difference(_epoch).inDays;
  if (days < 0) return null;
  for (var y = 0; y < _longMonths.length; y++) {
    for (var m = 0; m < 12; m++) {
      final length = (_longMonths[y] >> m) & 1 == 1 ? 30 : 29;
      if (days < length) return HijriDate(_firstYear + y, m + 1, days + 1);
      days -= length;
    }
  }
  return null;
}
