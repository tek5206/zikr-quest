import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../l10n/app_language.dart';
import '../l10n/badge_translations.dart';
import '../l10n/content_translations.dart';
import '../l10n/strings.dart';
import '../models/app_badge.dart';
import '../models/dhikr.dart';
import '../state/stats_providers.dart';

/// Builds the premium "Dhikr Report" PDF (daily/weekly/monthly totals,
/// streaks and most-recited dhikrs — the same figures as [StatsScreen],
/// turned into a shareable/printable document) and hands it to the OS
/// share sheet via `printing`.
///
/// This file touches no app state directly: it is handed an already-computed
/// [DhikrStats] snapshot plus the current [AppLanguage] and dhikr catalog,
/// so it stays a pure "data in, PDF bytes out" service, easy to test and to
/// reuse (e.g. a future "email me my monthly report" feature).
class PdfReportService {
  PdfReportService._();

  // Brand colors, matched to AppTheme.navy / AppTheme.gold exactly so the
  // report reads as part of the same product, not a generic export.
  static const _navy = PdfColor.fromInt(0xFF0C3B2E);
  static const _gold = PdfColor.fromInt(0xFFFFBA00);
  static const _lightGrey = PdfColor.fromInt(0xFFF2F2F2);
  static const _midGrey = PdfColor.fromInt(0xFF8A8A8A);

  // rootBundle.load already hands back a ByteData scoped exactly to the
  // asset's own bytes — pw.Font.ttf wants that same type, so it is kept as
  // ByteData end to end rather than round-tripped through Uint8List (whose
  // .buffer.asByteData() would re-expose the WHOLE underlying buffer, not
  // just this asset's slice of it, if the buffer were ever shared/offset).
  static Future<pw.Font> _loadFont(String assetPath) async {
    final data = await rootBundle.load(assetPath);
    return pw.Font.ttf(data);
  }

  /// A script-specific fallback font for the few languages whose labels
  /// aren't in the Latin alphabet (Arabic/Bengali/Hindi) — handed to the
  /// document's theme as `fontFallback` so a label in that script and a
  /// Latin-script dhikr transliteration or number can sit in the same
  /// string/paragraph without either glyph set turning into tofu boxes.
  static Future<pw.Font?> _scriptFallback(AppLanguage lang) async {
    final asset = switch (lang) {
      AppLanguage.ar => 'assets/fonts/pdf/NotoSansArabic.ttf',
      AppLanguage.bn => 'assets/fonts/pdf/NotoSansBengali.ttf',
      AppLanguage.hi => 'assets/fonts/pdf/NotoSansDevanagari.ttf',
      AppLanguage.en || AppLanguage.tr || AppLanguage.es || AppLanguage.de => null,
    };
    if (asset == null) return null;
    return _loadFont(asset);
  }

  /// Renders the report and returns the raw PDF bytes.
  ///
  /// [earnedBadgeIds] is optional because badges (unlike every other figure
  /// in this report) live in Firestore, not the local Hive data — a signed-
  /// out user simply has none to pass. When empty, the whole "Badges"
  /// section is left out rather than printed with nothing in it.
  static Future<Uint8List> buildReport({
    required AppLanguage lang,
    required DhikrStats stats,
    required List<Dhikr> catalog,
    Set<String> earnedBadgeIds = const {},
  }) async {
    final base = await _loadFont('assets/fonts/pdf/DejaVuSans.ttf');
    final bold = await _loadFont('assets/fonts/pdf/DejaVuSans-Bold.ttf');
    final fallback = await _scriptFallback(lang);
    final isRtl = lang.isRtl;
    final dir = isRtl ? pw.TextDirection.rtl : pw.TextDirection.ltr;

    final doc = pw.Document(
      theme: pw.ThemeData.withFont(
        base: base,
        bold: bold,
        fontFallback: fallback == null ? const [] : [fallback],
      ),
    );

    final now = DateTime.now();
    // Built from this file's own 'mo_<n>' abbreviations rather than intl's
    // locale-aware DateFormat: the app never calls initializeDateFormatting,
    // so DateFormat.yMMMMd(lang.code) would throw for every locale but 'en'
    // the first time a non-English user generates a report.
    final formattedDate = '${now.day} ${S.t(lang, 'mo_${now.month}')} ${now.year}';
    final generatedOn = S.t(lang, 'statsPdfGeneratedOn', {'date': formattedDate});

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(28, 28, 28, 28),
        header: (context) => _Header(lang: lang, generatedOn: generatedOn),
        footer: (context) => _Footer(),
        build: (context) => [
          pw.Directionality(
            textDirection: dir,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                pw.SizedBox(height: 14),
                _SummaryGrid(stats: stats, lang: lang),
                pw.SizedBox(height: 18),
                _SectionTitle(S.t(lang, 'dailyChartTitle')),
                _BarChart(
                  values: stats.daily,
                  labelFor: (i, len) {
                    final date = now.subtract(Duration(days: len - 1 - i));
                    return S.t(lang, 'wd_${date.weekday}');
                  },
                ),
                pw.SizedBox(height: 18),
                _SectionTitle(S.t(lang, 'weeklyChartTitle')),
                _BarChart(
                  values: stats.weekly,
                  labelFor: (i, len) {
                    final weeksAgo = len - 1 - i;
                    final end = now.subtract(Duration(days: weeksAgo * 7));
                    return '${end.day} ${S.t(lang, 'mo_${end.month}')}';
                  },
                ),
                pw.SizedBox(height: 18),
                _SectionTitle(S.t(lang, 'monthlyChartTitle')),
                _BarChart(
                  values: stats.monthly,
                  labelFor: (i, len) {
                    final monthsAgo = len - 1 - i;
                    final target = DateTime(now.year, now.month - monthsAgo, 1);
                    return S.t(lang, 'mo_${target.month}');
                  },
                ),
                pw.SizedBox(height: 18),
                _SectionTitle(S.t(lang, 'topDhikrsTitle')),
                pw.SizedBox(height: 6),
                _TopDhikrsTable(stats: stats, catalog: catalog, lang: lang),
                // Badges live in Firestore, not the local data every other
                // section is built from, so a signed-out user (or one with
                // nothing earned yet) simply gets no section here — never
                // an empty "Badges" heading with nothing under it.
                if (earnedBadgeIds.isNotEmpty) ...[
                  pw.SizedBox(height: 18),
                  _SectionTitle(S.t(lang, 'badges')),
                  pw.SizedBox(height: 6),
                  _BadgesSection(earnedBadgeIds: earnedBadgeIds, lang: lang),
                ],
              ],
            ),
          ),
        ],
      ),
    );

    return doc.save();
  }

  /// Hands the finished PDF to the OS share sheet (same mechanism as
  /// AirPrint/"Save to Files" on iOS, the system share sheet on Android) so
  /// the user can save, print or send it on without this app needing its
  /// own file-picker or storage-permission flow.
  static Future<void> shareReport(Uint8List bytes, {required String fileName}) {
    return Printing.sharePdf(bytes: bytes, filename: fileName);
  }
}

class _Header extends pw.StatelessWidget {
  final AppLanguage lang;
  final String generatedOn;
  _Header({required this.lang, required this.generatedOn});

  @override
  pw.Widget build(pw.Context context) {
    // Only drawn on the first page — a running header on every page would
    // repeat the title and generation date, which adds noise, not clarity.
    if (context.pageNumber > 1) return pw.SizedBox();
    return pw.Container(
      padding: const pw.EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: const pw.BoxDecoration(color: PdfReportService._navy),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Daily Evrad',
                style: pw.TextStyle(
                  color: PdfReportService._gold,
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              pw.SizedBox(height: 3),
              pw.Text(
                S.t(lang, 'statsPdfReportTitle'),
                style: const pw.TextStyle(color: PdfColor.fromInt(0xFFFFFFFF), fontSize: 12),
              ),
            ],
          ),
          pw.Text(
            generatedOn,
            style: const pw.TextStyle(color: PdfColor.fromInt(0xFFCCCCCC), fontSize: 9),
          ),
        ],
      ),
    );
  }
}

class _Footer extends pw.StatelessWidget {
  _Footer();

  @override
  pw.Widget build(pw.Context context) {
    return pw.Container(
      margin: const pw.EdgeInsets.only(top: 10),
      padding: const pw.EdgeInsets.only(top: 6),
      decoration: const pw.BoxDecoration(
        border: pw.Border(top: pw.BorderSide(color: PdfReportService._midGrey, width: 0.5)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            'Daily Evrad',
            style: const pw.TextStyle(color: PdfReportService._midGrey, fontSize: 8),
          ),
          pw.Text(
            '${context.pageNumber} / ${context.pagesCount}',
            style: const pw.TextStyle(color: PdfReportService._midGrey, fontSize: 8),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends pw.StatelessWidget {
  final String text;
  _SectionTitle(this.text);

  @override
  pw.Widget build(pw.Context context) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 8),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontWeight: pw.FontWeight.bold,
          fontSize: 12,
          color: PdfReportService._navy,
        ),
      ),
    );
  }
}

class _SummaryGrid extends pw.StatelessWidget {
  final DhikrStats stats;
  final AppLanguage lang;
  _SummaryGrid({required this.stats, required this.lang});

  @override
  pw.Widget build(pw.Context context) {
    final items = [
      (S.t(lang, 'totalAllTime'), '${stats.totalAllTime}'),
      (S.t(lang, 'currentStreakLabel'), '${stats.currentStreak} ${S.t(lang, 'daysUnit')}'),
      (S.t(lang, 'longestStreakLabel'), '${stats.longestStreak} ${S.t(lang, 'daysUnit')}'),
      (S.t(lang, 'activeDaysLabel'), '${stats.activeDaysCount} ${S.t(lang, 'daysUnit')}'),
    ];
    return pw.Row(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) pw.SizedBox(width: 8),
          pw.Expanded(
            child: pw.Container(
              padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              decoration: pw.BoxDecoration(
                color: PdfReportService._lightGrey,
                borderRadius: pw.BorderRadius.circular(6),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    items[i].$2,
                    style: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold,
                      fontSize: 14,
                      color: PdfReportService._navy,
                    ),
                  ),
                  pw.SizedBox(height: 2),
                  pw.Text(
                    items[i].$1,
                    style: const pw.TextStyle(fontSize: 8, color: PdfReportService._midGrey),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// A simple hand-drawn bar chart (no fl_chart equivalent exists for the pdf
/// package's canvas) — each bar's height is proportional to its value
/// relative to the series' own max, with the value and a date/weekday
/// label printed above/below it. The final (most recent) bar is drawn in
/// gold to match the in-app charts' "this is where we are now" highlight.
class _BarChart extends pw.StatelessWidget {
  final List<int> values;
  final String Function(int index, int length) labelFor;
  static const _maxBarHeight = 70.0;

  _BarChart({required this.values, required this.labelFor});

  @override
  pw.Widget build(pw.Context context) {
    if (values.isEmpty) return pw.SizedBox();
    final maxVal = values.reduce((a, b) => a > b ? a : b);
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(vertical: 8),
      decoration: pw.BoxDecoration(
        color: PdfReportService._lightGrey,
        borderRadius: pw.BorderRadius.circular(6),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < values.length; i++)
            pw.Expanded(
              child: pw.Column(
                mainAxisAlignment: pw.MainAxisAlignment.end,
                children: [
                  pw.Text('${values[i]}', style: const pw.TextStyle(fontSize: 6.5)),
                  pw.SizedBox(height: 2),
                  pw.Container(
                    height: maxVal == 0 ? 2 : (values[i] / maxVal) * _maxBarHeight + 2,
                    margin: const pw.EdgeInsets.symmetric(horizontal: 2),
                    decoration: pw.BoxDecoration(
                      color: i == values.length - 1 ? PdfReportService._gold : PdfReportService._navy,
                      borderRadius: const pw.BorderRadius.all(pw.Radius.circular(2)),
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    labelFor(i, values.length),
                    style: const pw.TextStyle(fontSize: 6, color: PdfReportService._midGrey),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Earned-only badge list (see [PdfReportService.buildReport]'s doc on
/// [earnedBadgeIds] for why locked badges are never shown here) — each row
/// is the badge's emoji, its localized title/description, and a count line
/// ("X of Y earned") above the list.
class _BadgesSection extends pw.StatelessWidget {
  final Set<String> earnedBadgeIds;
  final AppLanguage lang;
  _BadgesSection({required this.earnedBadgeIds, required this.lang});

  @override
  pw.Widget build(pw.Context context) {
    final earned = allBadges.where((b) => earnedBadgeIds.contains(b.id)).toList();
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        pw.Text(
          S.t(lang, 'statsPdfBadgesCount', {
            'earned': '${earned.length}',
            'total': '${allBadges.length}',
          }),
          style: const pw.TextStyle(fontSize: 8.5, color: PdfReportService._midGrey),
        ),
        pw.SizedBox(height: 6),
        for (final badge in earned)
          pw.Padding(
            padding: const pw.EdgeInsets.symmetric(vertical: 3),
            child: pw.Row(
              children: [
                pw.Text(badge.emoji, style: const pw.TextStyle(fontSize: 14)),
                pw.SizedBox(width: 8),
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        BadgeTranslations.title(badge, lang),
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9.5),
                      ),
                      pw.Text(
                        BadgeTranslations.description(badge, lang),
                        style: const pw.TextStyle(fontSize: 8, color: PdfReportService._midGrey),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _TopDhikrsTable extends pw.StatelessWidget {
  final DhikrStats stats;
  final List<Dhikr> catalog;
  final AppLanguage lang;
  _TopDhikrsTable({required this.stats, required this.catalog, required this.lang});

  @override
  pw.Widget build(pw.Context context) {
    if (stats.topDhikrs.isEmpty) {
      return pw.Text(
        S.t(lang, 'noStatsYet'),
        style: const pw.TextStyle(fontSize: 9, color: PdfReportService._midGrey),
      );
    }
    final maxVal = stats.topDhikrs.first.value;
    return pw.Column(
      children: [
        for (final entry in stats.topDhikrs)
          pw.Padding(
            padding: const pw.EdgeInsets.symmetric(vertical: 4),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      ContentTranslations.dhikrTransliteration(
                        catalog.firstWhere(
                          (d) => d.id == entry.key,
                          orElse: () => Dhikr(
                            id: entry.key,
                            arabic: '',
                            transliteration: entry.key,
                            meaning: '',
                            targetPresets: const [33],
                            defaultTarget: 33,
                          ),
                        ),
                        lang,
                      ),
                      style: const pw.TextStyle(fontSize: 9.5),
                    ),
                    pw.Text('${entry.value}', style: const pw.TextStyle(fontSize: 9.5)),
                  ],
                ),
                pw.SizedBox(height: 3),
                // pw (unlike Flutter's widgets) has no FractionallySizedBox,
                // so the proportional bar is built the same way a plain
                // Flutter Row+Expanded(flex: …) fallback would: two Expanded
                // segments whose flex values are the fraction and its
                // remainder (scaled to whole numbers, since flex must be an
                // int), filled and empty.
                pw.ClipRRect(
                  horizontalRadius: 3,
                  verticalRadius: 3,
                  child: pw.Container(
                    height: 5,
                    color: PdfReportService._lightGrey,
                    child: pw.Row(
                      children: [
                        pw.Expanded(
                          // Expanded/flex needs a positive int on every
                          // branch (0 is rejected), so both segments are
                          // clamped to at least 1 out of 1000.
                          flex: (maxVal == 0 ? 1 : ((entry.value / maxVal) * 1000).round())
                              .clamp(1, 999),
                          child: pw.Container(color: PdfReportService._navy),
                        ),
                        pw.Expanded(
                          flex: (1000 -
                                  (maxVal == 0 ? 1 : ((entry.value / maxVal) * 1000).round()))
                              .clamp(1, 999),
                          child: pw.Container(),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
