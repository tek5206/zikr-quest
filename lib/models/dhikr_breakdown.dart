import 'dart:math';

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

/// Splits [beads] beads over [values] in proportion, returning one bead count
/// per value. They always add up to [beads], unless every value is 0. A value
/// above 0 gets at least one bead, so nothing counted is missing from the
/// ring; the biggest share makes up for it.
List<int> shareBeads(List<int> values, int beads) {
  final total = values.fold(0, (a, b) => a + b);
  if (total == 0) return List.filled(values.length, 0);
  final shares = [for (final v in values) v == 0 ? 0 : max(1, v * beads ~/ total)];
  double error(int i) => values[i] * beads / total - shares[i];
  final counted = [for (var i = 0; i < values.length; i++) if (values[i] > 0) i];
  int sum() => shares.fold(0, (a, b) => a + b);
  while (sum() < beads) {
    shares[counted.reduce((a, b) => error(b) > error(a) ? b : a)]++;
  }
  while (sum() > beads) {
    shares[counted.reduce((a, b) => shares[b] > shares[a] ? b : a)]--;
  }
  return shares;
}

/// How many of [beads] beads are lit at [count] out of [target]. The first
/// count already lights one, and the last bead waits for the target.
int litBeads(int count, int target, int beads) {
  if (count <= 0 || target <= 0) return 0;
  if (count >= target) return beads;
  return (count * beads ~/ target).clamp(1, beads - 1);
}
