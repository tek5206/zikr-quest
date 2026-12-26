/// One row of the home screen's dhikr breakdown: a dhikr's share of today's
/// count and of the all-time count. [dhikrId] is null for "everything else".
class DhikrShare {
  final String? dhikrId;
  final int today;
  final int total;

  const DhikrShare({required this.dhikrId, required this.today, required this.total});
}

/// Picks the dhikrs worth naming in the today and all-time rings, which share
/// one legend, and folds the rest into a final "everything else" row.
///
/// The all-time favourite always gets a row. Today's leaders come next, so
/// that today's ring isn't one big "other" when someone starts a new dhikr;
/// any room left goes to the next all-time favourites. Rows are ordered by
/// all-time count. Both lists must be sorted, highest first.
List<DhikrShare> buildDhikrBreakdown({
  required List<MapEntry<String, int>> today,
  required List<MapEntry<String, int>> allTime,
  int namedRows = 3,
}) {
  final todayById = Map.fromEntries(today);
  final totalById = Map.fromEntries(allTime);
  final named = <String>{
    ...allTime.take(1).map((e) => e.key),
    ...today.take(namedRows - 1).map((e) => e.key),
    ...allTime.map((e) => e.key),
  }.take(namedRows).toList()
    ..sort((a, b) => (totalById[b] ?? 0).compareTo(totalById[a] ?? 0));

  final rows = [
    for (final id in named)
      DhikrShare(dhikrId: id, today: todayById[id] ?? 0, total: totalById[id] ?? 0),
  ];
  int rest(Map<String, int> counts) =>
      counts.entries.where((e) => !named.contains(e.key)).fold(0, (sum, e) => sum + e.value);
  final other = DhikrShare(dhikrId: null, today: rest(todayById), total: rest(totalById));
  return [...rows, if (other.today > 0 || other.total > 0) other];
}
