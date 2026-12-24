import 'dart:math';

/// Plausible-looking placeholder numbers shown, blurred, behind a locked
/// stats chart or ranked list — never real user data (a dimmed-but-legible
/// real chart would leak actual counts through the blur/opacity). Every
/// function here is a pure function of a [tag] (identifying which widget
/// it's for) and today's date: same tag, same day → same numbers, so nothing
/// re-randomizes and flickers across rebuilds within a session, but the
/// numbers aren't hardcoded forever either — they quietly shift day to day.
Random _seededRandom(String tag) {
  final today = DateTime.now();
  final dateTag = today.year * 10000 + today.month * 100 + today.day;
  return Random(tag.hashCode ^ dateTag);
}

/// A fake bar-chart series of [length] values (e.g. 6 fake months) in
/// [min]..[max], trending gently upward toward the most recent bar so it
/// reads as "steady, growing activity" rather than noise.
List<int> fakeSeries(String tag, int length, {int min = 20, int max = 140}) {
  final rnd = _seededRandom(tag);
  final span = max - min;
  return [
    for (var i = 0; i < length; i++)
      min + (span * (i + 1) / length).round() - rnd.nextInt((span / 3).clamp(1, span).round()),
  ].map((v) => v.clamp(min, max)).toList();
}

/// A fake day-by-day series sized [length] (for a yearly heatmap) — most
/// days a modest count, roughly a third left at zero, so the grid reads
/// like a real, slightly-uneven activity pattern instead of either a blank
/// grid or a suspiciously solid block of color.
List<int> fakeHeatmapSeries(String tag, int length) {
  final rnd = _seededRandom(tag);
  return [
    for (var i = 0; i < length; i++) (rnd.nextDouble() < 0.3) ? 0 : 5 + rnd.nextInt(55),
  ];
}

/// A fake ranked list (e.g. "top dhikrs" / "most-prayed nafile"): picks
/// [count] ids at random from [ids] and pairs each with a descending fake
/// count, so it renders exactly like a real ranking card.
List<MapEntry<String, int>> fakeRanking(String tag, List<String> ids, {int count = 5}) {
  if (ids.isEmpty) return const [];
  final rnd = _seededRandom(tag);
  final picked = [...ids]..shuffle(rnd);
  final n = count.clamp(0, picked.length);
  final counts = [
    for (var i = 0; i < n; i++) 210 - i * 28 - rnd.nextInt(18),
  ];
  return [for (var i = 0; i < n; i++) MapEntry(picked[i], counts[i].clamp(1, 999))];
}
