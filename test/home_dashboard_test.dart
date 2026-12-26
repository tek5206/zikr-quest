// The home dashboard's layout and its dhikr charts.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:zikr_quest/l10n/app_language.dart';
import 'package:zikr_quest/l10n/strings.dart';
import 'package:zikr_quest/models/dhikr_breakdown.dart';
import 'package:zikr_quest/models/prayer_settings.dart';
import 'package:zikr_quest/screens/home_dashboard_screen.dart';
import 'package:zikr_quest/state/profile_providers.dart';
import 'package:zikr_quest/state/stats_providers.dart';
import 'package:zikr_quest/widgets/prayer_times_card.dart';

import 'prayer_times_card_test.dart' show FakeRepository, app, loadRoboto, london;

DhikrStats statsFor({
  Map<String, int> today = const {},
  Map<String, int> allTime = const {},
  String? last,
  List<int> week = const [],
}) {
  int sum(Map<String, int> m) => m.values.fold(0, (a, b) => a + b);
  return DhikrStats(
    daily: const [],
    weekly: const [],
    monthly: const [],
    topDhikrs: const [],
    activeDaysCount: 0,
    totalAllTime: sum(allTime),
    currentStreak: 0,
    longestStreak: 0,
    weekChangePercent: null,
    todayTotal: sum(today),
    lastActiveDhikrId: last,
    todayByDhikr: today.entries.toList(),
    allTimeByDhikr: allTime.entries.toList(),
    lastDhikrToday: today[last] ?? 0,
    mostPulledWeek: week,
    nafileDaily: const [],
    nafileWeekly: const [],
    nafileMonthly: const [],
    nafileWeeklyBreakdown: const [],
  );
}

final sampleStats = statsFor(
  today: const {'subhanallah': 99, 'elhamdulillah': 66, 'allahuekber': 34, 'salavat': 20},
  allTime: const {
    'estagfirullah': 4200,
    'subhanallah': 3300,
    'elhamdulillah': 1980,
    'salavat': 900,
    'allahuekber': 700,
  },
  last: 'elhamdulillah',
  week: const [100, 300, 0, 200, 500, 400, 0],
);

Widget home(AppLanguage lang, DhikrStats stats, {int qada = 3, double scale = 1, bool dark = false}) =>
    app(
      lang: lang,
      repository: FakeRepository(lang.code, const PrayerSettings(city: london)),
      textScale: scale,
      dark: dark,
      overrides: <Override>[
        dhikrStatsProvider.overrideWithValue(stats),
        pendingQadaCountProvider.overrideWithValue(qada),
      ],
      child: const HomeDashboardScreen(),
    );

void main() {
  setUpAll(loadRoboto);

  void useTallPhone(WidgetTester tester, double width) {
    tester.view.physicalSize = Size(width, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('missed prayers sit right under the prayer times; nothing is locked',
      (tester) async {
    useTallPhone(tester, 390);
    await tester.pumpWidget(home(AppLanguage.tr, sampleStats));
    await tester.pumpAndSettle();

    final card = tester.getRect(find.byType(PrayerTimesCard));
    final qada = tester.getRect(find.text('Kazası kılınmamış 3 namazın var'));
    final totals = tester.getRect(find.text(S.t(AppLanguage.tr, 'todayDhikrTotalLabel')));
    expect(qada.top, inInclusiveRange(card.bottom, card.bottom + 40));
    expect(totals.top, greaterThan(qada.bottom));
    expect(find.byIcon(Icons.lock_outline), findsNothing);
  });

  testWidgets('no missed prayers, no reminder', (tester) async {
    useTallPhone(tester, 390);
    await tester.pumpWidget(home(AppLanguage.tr, sampleStats, qada: 0));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.notification_important_outlined), findsNothing);
  });

  testWidgets('shows both totals, the last dhikr and the most recited one', (tester) async {
    useTallPhone(tester, 390);
    await tester.pumpWidget(home(AppLanguage.en, sampleStats));
    await tester.pumpAndSettle();

    expect(find.text('219'), findsOneWidget); // today
    expect(find.text('11080'), findsOneWidget); // all time
    expect(find.text('66/33', findRichText: true), findsOneWidget);
    expect(find.text('Astaghfirullah'), findsNWidgets(2)); // legend and card
    expect(find.text('4200'), findsNWidgets(2));
    expect(find.text('Other'), findsOneWidget);
    expect(find.text('1600'), findsOneWidget); // salavat + allahuekber
  });

  testWidgets('a new user sees a prompt instead of empty charts', (tester) async {
    useTallPhone(tester, 390);
    await tester.pumpWidget(home(AppLanguage.en, statsFor()));
    await tester.pumpAndSettle();
    expect(find.text(S.t(AppLanguage.en, 'noDhikrYetLabel')), findsOneWidget);
    expect(find.text(S.t(AppLanguage.en, 'todayDhikrTotalLabel')), findsNothing);
  });

  for (final lang in AppLanguage.values) {
    testWidgets('fits a small phone with large text in ${lang.englishName}', (tester) async {
      useTallPhone(tester, 320);
      for (final scale in [1.0, 1.6]) {
        await tester.pumpWidget(home(lang, sampleStats, scale: scale));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'at $scale');
      }
    });
  }

  testWidgets('Arabic shows the Arabic names', (tester) async {
    useTallPhone(tester, 390);
    await tester.pumpWidget(home(AppLanguage.ar, sampleStats));
    await tester.pumpAndSettle();
    expect(find.text('Astaghfirullah'), findsNothing);
    expect(find.text('أَسْتَغْفِرُ اللّٰهَ'), findsWidgets);
  });

  testWidgets('counts are recomputed when a new day begins', (tester) async {
    useTallPhone(tester, 390);
    var computed = 0;
    var now = DateTime(2026, 12, 26, 23, 59, 30);
    await tester.pumpWidget(app(
      lang: AppLanguage.en,
      repository: FakeRepository('en', const PrayerSettings(city: london)),
      clock: () => now,
      overrides: <Override>[
        statsDayProvider.overrideWith((ref) => DateTime(2026, 12, 26)),
        pendingQadaCountProvider.overrideWithValue(0),
        dhikrStatsProvider.overrideWith((ref) {
          ref.watch(statsDayProvider);
          computed++;
          return sampleStats;
        }),
      ],
      child: const HomeDashboardScreen(),
    ));
    await tester.pumpAndSettle();
    expect(computed, 1);
    now = DateTime(2026, 12, 27, 0, 0, 1);
    await tester.pump(const Duration(seconds: 31));
    await tester.pump();
    expect(computed, 2);
  });

  group('buildDhikrBreakdown', () {
    List<MapEntry<String, int>> entries(Map<String, int> m) => m.entries.toList();

    test('names the favourite and today\'s leaders, folds the rest', () {
      final rows = buildDhikrBreakdown(
        today: entries(const {'new': 50, 'b': 10, 'a': 5}),
        allTime: entries(const {'a': 900, 'b': 500, 'c': 400, 'new': 50}),
      );
      expect(rows.map((r) => r.dhikrId), ['a', 'b', 'new', null]);
      expect(rows.last.total, 400);
      expect(rows.last.today, 0);
      expect(rows.fold<int>(0, (s, r) => s + r.today), 65);
      expect(rows.fold<int>(0, (s, r) => s + r.total), 1850);
    });

    test('has no "other" row when everything is named', () {
      final rows = buildDhikrBreakdown(
        today: const [],
        allTime: entries(const {'a': 9, 'b': 5}),
      );
      expect(rows.map((r) => r.dhikrId), ['a', 'b']);
    });
  });

  group('shareBeads', () {
    test('hands out every bead in proportion', () {
      expect(shareBeads([99, 66, 0, 54], 33), [15, 10, 0, 8]);
      expect(shareBeads([1, 1, 1], 33), [11, 11, 11]);
      expect(shareBeads([5], 33), [33]);
    });

    test('keeps a bead for tiny counts', () {
      expect(shareBeads([100000, 1, 1, 1], 33), [30, 1, 1, 1]);
    });

    test('nothing counted, no beads', () {
      expect(shareBeads([0, 0], 33), [0, 0]);
      expect(shareBeads([], 33), isEmpty);
    });
  });

  test('litBeads shows a start early and completion only at the target', () {
    expect(litBeads(0, 100, 33), 0);
    expect(litBeads(1, 1000, 33), 1);
    expect(litBeads(50, 100, 33), 16);
    expect(litBeads(999, 1000, 33), 32);
    expect(litBeads(100, 100, 33), 33);
    expect(litBeads(66, 33, 33), 33);
  });
}
