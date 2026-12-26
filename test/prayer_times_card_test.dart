// The home screen's prayer card at a pinned moment: what it says, where it
// falls back, and that it fits small screens in every language.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:zikr_quest/data/city_directory.dart';
import 'package:zikr_quest/data/dhikr_repository.dart';
import 'package:zikr_quest/l10n/app_language.dart';
import 'package:zikr_quest/l10n/strings.dart';
import 'package:zikr_quest/models/dhikr.dart';
import 'package:zikr_quest/models/prayer_settings.dart';
import 'package:zikr_quest/screens/prayer_settings_screen.dart';
import 'package:zikr_quest/state/prayer_times_providers.dart';
import 'package:zikr_quest/state/providers.dart';
import 'package:zikr_quest/theme/app_theme.dart';
import 'package:zikr_quest/widgets/prayer_times_card.dart';

const london = PrayerCity(
  name: 'London',
  countryCode: 'GB',
  latitude: 51.5074,
  longitude: -0.1278,
  timeZone: 'Europe/London',
);

class FakeRepository extends Fake implements DhikrRepository {
  FakeRepository(this.languageCode, this.prayerSettings);

  @override
  final String languageCode;

  @override
  PrayerSettings prayerSettings;

  @override
  Future<void> savePrayerSettings(PrayerSettings settings) async => prayerSettings = settings;

  @override
  String? get beadSkinCode => null;

  @override
  List<Dhikr> get customDhikrs => const [];

  @override
  int todayFor(String dhikrId) => 0;

  @override
  int? customTargetFor(String dhikrId) => null;
}

Widget app({
  required AppLanguage lang,
  required FakeRepository repository,
  Widget child = const SingleChildScrollView(
    padding: EdgeInsets.all(16),
    child: PrayerTimesCard(),
  ),
  double textScale = 1,
  bool dark = false,
  String? deviceZone = 'Europe/London',
  List<Override> overrides = const [],
  DateTime Function()? clock,
}) {
  return ProviderScope(
    overrides: [
      ...overrides,
      dhikrRepositoryProvider.overrideWithValue(repository),
      clockProvider.overrideWithValue(clock ?? () => DateTime.utc(2026, 12, 26, 13, 23)),
      deviceTimeZoneProvider.overrideWith((ref) async => deviceZone),
      cityDirectoryProvider.overrideWith((ref) async => CityDirectory.parse(
            'Europe/London\nLondon\tGB\t51.507\t-0.128\t0\tlondra\n',
            'code\ten\ttr\nGB\tUnited Kingdom\tBirleşik Krallık\n',
          )),
    ],
    child: MaterialApp(
      theme: dark ? AppTheme.dark() : AppTheme.light(),
      locale: lang.locale,
      supportedLocales: AppLanguage.values.map((l) => l.locale),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, app) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(alwaysUse24HourFormat: true, textScaler: TextScaler.linear(textScale)),
        child: app!,
      ),
      home: Scaffold(body: child),
    ),
  );
}

/// The test default font draws every letter as a full square, which would
/// report overflows no real phone has. Uses the SDK's own Roboto if present.
Future<void> loadRoboto() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root == null) return;
  final fonts = '$root/bin/cache/artifacts/material_fonts';
  for (final (family, files) in const [
    ('Roboto', ['Roboto-Regular.ttf', 'Roboto-Medium.ttf', 'Roboto-Bold.ttf']),
    ('MaterialIcons', ['MaterialIcons-Regular.otf']),
  ]) {
    final loader = FontLoader(family);
    for (final file in files) {
      final font = File('$fonts/$file');
      if (font.existsSync()) {
        loader.addFont(font.readAsBytes().then((b) => ByteData.sublistView(b)));
      }
    }
    await loader.load();
  }
}

Widget _longDates(AppLanguage lang, FakeRepository repository, double scale) => app(
      lang: lang,
      repository: repository,
      textScale: scale,
      clock: () => DateTime.utc(2026, 11, 8, 19, 30), // late Jumada I
    );

void main() {
  setUpAll(loadRoboto);

  testWidgets('shows Diyanet times for a Turkish speaker in London', (tester) async {
    final repository = FakeRepository('tr', const PrayerSettings(city: london));
    await tester.pumpWidget(app(lang: AppLanguage.tr, repository: repository));
    await tester.pumpAndSettle();

    expect(find.text('London'), findsOneWidget);
    expect(find.text('17 Recep 1448'), findsOneWidget);
    expect(find.text('İkindi vaktine kalan'), findsOneWidget);
    expect(find.text('22 dk'), findsOneWidget);
    expect(find.text('06:01'), findsOneWidget);
    expect(find.text('12:06'), findsOneWidget);
    expect(find.textContaining('Diyanet (yaklaşık)'), findsOneWidget);
    expect(find.text(S.t(AppLanguage.tr, 'prayerCityGuessed')), findsNothing);
  });

  testWidgets('guesses the city from the time zone and says so', (tester) async {
    final repository = FakeRepository('en', const PrayerSettings());
    await tester.pumpWidget(app(lang: AppLanguage.en, repository: repository));
    await tester.pumpAndSettle();

    expect(find.text('London'), findsOneWidget);
    expect(find.text(S.t(AppLanguage.en, 'prayerCityGuessed')), findsOneWidget);
    expect(find.textContaining('Moonsighting Committee'), findsOneWidget);
  });

  testWidgets('falls back to Makkah when the device has no usable zone', (tester) async {
    final repository = FakeRepository('en', const PrayerSettings());
    await tester.pumpWidget(
        app(lang: AppLanguage.en, repository: repository, deviceZone: null));
    await tester.pumpAndSettle();

    expect(find.text('Makkah'), findsOneWidget);
    expect(find.textContaining('Umm al-Qura'), findsOneWidget);
  });

  testWidgets('tasbihat lists the three dhikrs with their targets', (tester) async {
    final repository = FakeRepository('en', const PrayerSettings(city: london));
    await tester.pumpWidget(app(lang: AppLanguage.en, repository: repository));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tasbihat'));
    await tester.pumpAndSettle();

    expect(find.text('×33'), findsNWidgets(2));
    expect(find.text('×34'), findsOneWidget);
  });

  testWidgets('settings: picking a method and a correction is saved', (tester) async {
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repository = FakeRepository('en', const PrayerSettings(city: london));
    await tester.pumpWidget(app(
      lang: AppLanguage.en,
      repository: repository,
      child: const PrayerSettingsScreen(),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Calculation method'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Muslim World League'));
    await tester.pumpAndSettle();
    expect(repository.prayerSettings.method, PrayerMethod.muslimWorldLeague);

    await tester.tap(find.byTooltip('Isha +1'));
    await tester.pumpAndSettle();
    expect(repository.prayerSettings.offsets, {PrayerSlot.isha: 1});
    expect(repository.prayerSettings.method, PrayerMethod.muslimWorldLeague);
  });

  for (final lang in AppLanguage.values) {
    testWidgets('fits a small phone with large text in ${lang.englishName}', (tester) async {
      tester.view.physicalSize = const Size(320, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final scale in [1.0, 1.6]) {
        final repository = FakeRepository(lang.code, const PrayerSettings(city: london));
        await tester.pumpWidget(app(lang: lang, repository: repository, textScale: scale));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'card at $scale');
        // The longest Hijri month names, and hours left rather than minutes.
        await tester.pumpWidget(_longDates(lang, repository, scale));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'long Hijri date at $scale');
        await tester.pumpWidget(app(
          lang: lang,
          repository: repository,
          textScale: scale,
          child: const PrayerSettingsScreen(),
        ));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'settings at $scale');
      }
    });
  }
}
