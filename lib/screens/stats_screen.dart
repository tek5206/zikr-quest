import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_language.dart';
import '../l10n/content_translations.dart';
import '../l10n/nafile_translations.dart';
import '../l10n/strings.dart';
import '../models/dhikr.dart';
import '../services/pdf_report_service.dart';
import '../state/bead_skin_provider.dart';
import '../state/locale_provider.dart';
import '../state/profile_providers.dart';
import '../state/providers.dart';
import '../state/stats_providers.dart';
import '../theme/app_theme.dart';
import '../utils/fake_stats.dart';
import '../widgets/ltr_app_bar.dart';
import '../widgets/premium_locked_snackbar.dart';

/// A "nice", round step between y-axis gridlines (1/2/5/10 × a power of
/// ten) for roughly [targetDivisions] gridlines across the chart — the
/// standard approach so axis labels read as 20/40/60 rather than an
/// arbitrary 23/46/69.
double _niceAxisInterval(num maxValue, {int targetDivisions = 4}) {
  final raw = maxValue <= 0 ? 1.0 : maxValue / targetDivisions;
  final magnitude = math.pow(10, (math.log(raw) / math.ln10).floor()).toDouble();
  final residual = raw / magnitude;
  double step;
  if (residual <= 1) {
    step = 1;
  } else if (residual <= 2) {
    step = 2;
  } else if (residual <= 5) {
    step = 5;
  } else {
    step = 10;
  }
  return step * magnitude;
}

/// Bundles the derived axis bounds a bar chart needs: a round [interval]
/// between gridlines/labels and a [maxY] that is the next interval above
/// the tallest bar, so the top gridline never clips it.
({double interval, double maxY}) _axisBoundsFor(List<int> values) {
  final maxVal = values.isEmpty ? 0 : values.reduce((a, b) => a > b ? a : b);
  final interval = _niceAxisInterval(maxVal == 0 ? 4 : maxVal);
  final topValue = maxVal == 0 ? interval * 3 : (maxVal / interval).ceil() * interval;
  return (interval: interval, maxY: topValue + interval);
}

/// Shared left-axis (value) titles config — whole-number labels at each
/// [interval], in a muted color so the bars stay the visual focus. The
/// "what do these numbers mean" caption is drawn separately, once, as a
/// single rotated line to the left of the whole chart (see [_ChartCard]) —
/// not through fl_chart's own axis-name slot, which wraps it awkwardly.
AxisTitles _valueAxisTitles(BuildContext context, double interval) {
  return AxisTitles(
    sideTitles: SideTitles(
      showTitles: true,
      reservedSize: 34,
      interval: interval,
      getTitlesWidget: (value, meta) => Padding(
        padding: const EdgeInsets.only(right: 6),
        child: Text(
          value.round().toString(),
          textAlign: TextAlign.right,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ),
    ),
  );
}

/// Shared horizontal gridline config, drawn at each [interval] — subtle so
/// it reads as structure, not clutter, in both light and dark themes.
FlGridData _gridFor(BuildContext context, double interval) {
  final lineColor = Theme.of(context).colorScheme.outline.withAlpha(40);
  return FlGridData(
    show: true,
    drawVerticalLine: false,
    horizontalInterval: interval,
    getDrawingHorizontalLine: (_) => FlLine(color: lineColor, strokeWidth: 1),
  );
}

/// A professional-looking analytics screen: summary cards (all-time total,
/// streaks, active days), three bar charts (daily / weekly / monthly dhikr
/// counts) and a ranked breakdown of the most-recited dhikrs. Reads from
/// [dhikrStatsProvider], which is invalidated on every tap in
/// `CounterScreen` so the numbers are always current.
class StatsScreen extends ConsumerStatefulWidget {
  const StatsScreen({super.key});

  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen> {
  bool _isGeneratingPdf = false;

  /// Thin wrapper so every lock call site on this screen can keep calling
  /// `_showPremiumLockedSnackbar(lang, key)` unchanged; the actual toast
  /// (shared with the Home dashboard's own locked list) lives in
  /// `widgets/premium_locked_snackbar.dart`.
  void _showPremiumLockedSnackbar(AppLanguage lang, String messageKey) {
    showPremiumLockedSnackbar(context, lang, messageKey);
  }

  Future<void> _exportPdf(AppLanguage lang, DhikrStats stats) async {
    final messenger = ScaffoldMessenger.of(context);
    if (!(ref.read(premiumUnlockedProvider))) {
      _showPremiumLockedSnackbar(lang, 'statsPdfPremiumLocked');
      return;
    }
    if (_isGeneratingPdf) return;
    setState(() => _isGeneratingPdf = true);
    messenger
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(S.t(lang, 'statsPdfGenerating'))));
    try {
      final catalog = ref.read(dhikrListProvider);
      final earnedBadgeIds = ref.read(earnedBadgesProvider).asData?.value ?? const <String>{};
      final bytes = await PdfReportService.buildReport(
        lang: lang,
        stats: stats,
        catalog: catalog,
        earnedBadgeIds: earnedBadgeIds,
      );
      final now = DateTime.now();
      final stamp =
          '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
      await PdfReportService.shareReport(bytes, fileName: 'zikr_quest_rapor_$stamp.pdf');
    } catch (_) {
      // Rapor oluşturma/paylaşma başarısız olsa bile (ör. kullanıcı paylaşım
      // sayfasını iptal etti, ya da fontlar yüklenemedi) uygulamanın geri
      // kalanı etkilenmesin — kullanıcıya sessizce tekrar denemesi için
      // butonu normal haline döndürmek yeterli.
      if (mounted) {
        messenger
          ..clearSnackBars()
          ..showSnackBar(SnackBar(content: Text(S.t(lang, 'genericErrorTryAgain'))));
      }
    } finally {
      if (mounted) setState(() => _isGeneratingPdf = false);
    }
  }

  @override
  void initState() {
    super.initState();
    // Make sure the figures are current even if this screen was reached
    // without a dhikr tap happening first (e.g. straight from Settings).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        // ignore: unused_result
        ref.invalidate(dhikrStatsProvider);
      }
    });
  }

  /// Builds the Monday-first calendar grid for the yearly heatmap: start
  /// date (a Monday, roughly a year back), today (time-stripped), and the
  /// day-by-day totals spanning exactly that range — matching this app's
  /// existing Monday-first week convention (see PrayerTrackerScreen's own
  /// calendar). Reads straight from the repository (not [DhikrStats]) since
  /// its length depends on today's weekday and isn't fixed like the other
  /// charts' 7/8/6-item series.
  ({DateTime gridStart, DateTime today, List<int> series}) _yearlyHeatmapData() {
    final repo = ref.watch(dhikrRepositoryProvider);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    const totalDays = 371; // 53 full weeks
    final roughStart = today.subtract(const Duration(days: totalDays - 1));
    final mondayOffset = (roughStart.weekday - 1) % 7; // 0 if already Monday
    final gridStart = roughStart.subtract(Duration(days: mondayOffset));
    final spanDays = today.difference(gridStart).inDays + 1;
    return (gridStart: gridStart, today: today, series: repo.dailyTotalsSeries(days: spanDays));
  }

  /// Same grid window as [_yearlyHeatmapData], but counting nafile prayers
  /// done instead of dhikr taps.
  ({DateTime gridStart, DateTime today, List<int> series}) _nafileYearlyHeatmapData() {
    final repo = ref.watch(dhikrRepositoryProvider);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    const totalDays = 371; // 53 full weeks
    final roughStart = today.subtract(const Duration(days: totalDays - 1));
    final mondayOffset = (roughStart.weekday - 1) % 7; // 0 if already Monday
    final gridStart = roughStart.subtract(Duration(days: mondayOffset));
    final spanDays = today.difference(gridStart).inDays + 1;
    return (
      gridStart: gridStart,
      today: today,
      series: repo.nafileDailyTotalsSeries(days: spanDays),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final stats = ref.watch(dhikrStatsProvider);
    final hasAnyActivity = stats.totalAllTime > 0;
    final heatmap = _yearlyHeatmapData();
    final nafileHeatmap = _nafileYearlyHeatmapData();
    final isPremium = ref.watch(premiumUnlockedProvider);
    final catalog = ref.watch(dhikrListProvider);

    return Scaffold(
      appBar: LtrAppBar(AppBar(title: Text(S.t(lang, 'statsTitle')))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (!hasAnyActivity)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Text(
                S.t(lang, 'noStatsYet'),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
            ),
          _SummaryGrid(stats: stats, lang: lang),
          const SizedBox(height: 24),
          _SectionLabel(S.t(lang, 'dailyChartTitle')),
          const SizedBox(height: 10),
          _ChartCard(
            lang: lang,
            child: _DailyBarChart(values: stats.daily, lang: lang),
          ),
          const SizedBox(height: 24),
          _SectionLabel(S.t(lang, 'weeklyChartTitle')),
          const SizedBox(height: 4),
          _WeekChangeBadge(percent: stats.weekChangePercent, lang: lang),
          const SizedBox(height: 10),
          _ChartCard(
            lang: lang,
            child: _SimpleBarChart(values: stats.weekly, lang: lang),
          ),
          const SizedBox(height: 24),
          _SectionLabel(S.t(lang, 'monthlyChartTitle')),
          const SizedBox(height: 10),
          _ChartCard(
            lang: lang,
            isLocked: !isPremium,
            onLockedTap: () => _showPremiumLockedSnackbar(lang, 'statsMonthlyPremiumLocked'),
            child: _MonthlyBarChart(
              values: isPremium ? stats.monthly : fakeSeries('dhikrMonthly', 6, min: 40, max: 220),
              lang: lang,
            ),
          ),
          const SizedBox(height: 24),
          _YearlyHeatmapCard(
            lang: lang,
            isLocked: !isPremium,
            gridStart: heatmap.gridStart,
            today: heatmap.today,
            series: isPremium
                ? heatmap.series
                : fakeHeatmapSeries('dhikrYearly', heatmap.series.length),
            onLockedTap: () => _showPremiumLockedSnackbar(lang, 'statsYearlyPremiumLocked'),
          ),
          const SizedBox(height: 24),
          _SectionLabel(S.t(lang, 'topDhikrsTitle')),
          const SizedBox(height: 10),
          _TopDhikrsCard(
            entries: isPremium
                ? stats.topDhikrs
                : fakeRanking('topDhikrs', catalog.map((d) => d.id).toList()),
            catalog: catalog,
            lang: lang,
            isLocked: !isPremium,
            onLockedTap: () => _showPremiumLockedSnackbar(lang, 'statsTopDhikrsPremiumLocked'),
          ),
          const SizedBox(height: 24),
          _SectionLabel(S.t(lang, 'nafileDailyChartTitle')),
          const SizedBox(height: 10),
          _ChartCard(
            lang: lang,
            axisLabel: S.t(lang, 'nafileAxisCount'),
            child: _NafileWeeklyBarChart(values: stats.nafileDaily, lang: lang),
          ),
          const SizedBox(height: 10),
          _NafileBreakdownCard(
            entries: isPremium
                ? stats.nafileWeeklyBreakdown
                : fakeRanking('nafileBreakdown', nafilePrayers.map((p) => p.id).toList()),
            lang: lang,
            isLocked: !isPremium,
            onLockedTap: () => _showPremiumLockedSnackbar(lang, 'statsNafileBreakdownPremiumLocked'),
          ),
          const SizedBox(height: 24),
          _SectionLabel(S.t(lang, 'nafileWeeklyChartTitle')),
          const SizedBox(height: 10),
          _ChartCard(
            lang: lang,
            axisLabel: S.t(lang, 'nafileAxisCount'),
            child: _SimpleBarChart(
              values: stats.nafileWeekly,
              lang: lang,
              barColorOverride: AppTheme.nafileAccent,
            ),
          ),
          const SizedBox(height: 24),
          _SectionLabel(S.t(lang, 'nafileMonthlyChartTitle')),
          const SizedBox(height: 10),
          _ChartCard(
            lang: lang,
            axisLabel: S.t(lang, 'nafileAxisCount'),
            isLocked: !isPremium,
            onLockedTap: () => _showPremiumLockedSnackbar(lang, 'statsMonthlyPremiumLocked'),
            child: _MonthlyBarChart(
              values:
                  isPremium ? stats.nafileMonthly : fakeSeries('nafileMonthly', 6, min: 10, max: 60),
              lang: lang,
              barColorOverride: AppTheme.nafileAccent,
            ),
          ),
          const SizedBox(height: 24),
          _YearlyHeatmapCard(
            lang: lang,
            isLocked: !isPremium,
            gridStart: nafileHeatmap.gridStart,
            today: nafileHeatmap.today,
            series: isPremium
                ? nafileHeatmap.series
                : fakeHeatmapSeries('nafileYearly', nafileHeatmap.series.length),
            onLockedTap: () => _showPremiumLockedSnackbar(lang, 'statsYearlyPremiumLocked'),
            titleKey: 'nafileYearlyHeatmapTitle',
            accentColor: AppTheme.nafileAccent,
          ),
          const SizedBox(height: 24),
          _PdfExportButton(
            isLocked: !isPremium,
            isLoading: _isGeneratingPdf,
            label: S.t(lang, 'statsPdfExportButton'),
            onTap: () => _exportPdf(lang, stats),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 2),
      child: Text(
        text.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              letterSpacing: 0.6,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  final Widget child;
  final AppLanguage lang;
  /// Rotated axis caption; defaults to the dhikr-count label used by the
  /// three dhikr charts above. The nafile chart passes its own so it reads
  /// "Nafile prayers" instead of "Dhikr count".
  final String? axisLabel;
  /// Support-unlocked perk, same pattern as [_YearlyHeatmapCard]/
  /// [_PdfExportButton]: blurred + un-interactive + a small lock badge when
  /// locked, a tap nudging toward Settings → Support via [onLockedTap].
  /// Unused by the three always-free charts (daily/weekly/nafile), which
  /// just don't pass these — only the monthly chart does. IMPORTANT: when
  /// `isLocked` is true, [child] must already be built from placeholder
  /// data (see `utils/fake_stats.dart`), not the real series — blurring
  /// the real chart would still let its shape/relative heights leak
  /// through, which a flat dim never did either, but this makes it
  /// explicit rather than relying on blur strength alone.
  final bool isLocked;
  final VoidCallback? onLockedTap;
  const _ChartCard({
    required this.child,
    required this.lang,
    this.axisLabel,
    this.isLocked = false,
    this.onLockedTap,
  });

  @override
  Widget build(BuildContext context) {
    final chart = Padding(
      padding: const EdgeInsets.fromLTRB(4, 18, 16, 10),
      child: SizedBox(
        height: 190,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // A single rotated line of text ("Dhikr count"), drawn here
            // — outside fl_chart's own axis-name slot — so it lays out
            // as one line instead of wrapping into a letter-ladder: the
            // narrow column only constrains its *width*, and RotatedBox
            // swaps width/height for its child, giving the text the
            // chart's full height to fit on one line before rotating.
            SizedBox(
              width: 16,
              child: Center(
                child: RotatedBox(
                  quarterTurns: 3,
                  child: Text(
                    axisLabel ?? S.t(lang, 'chartAxisCount'),
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.visible,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                          fontSize: 9,
                        ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 2),
            Expanded(
              child: isLocked
                  ? IgnorePointer(
                      child: ImageFiltered(
                        imageFilter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                        child: child,
                      ),
                    )
                  : child,
            ),
          ],
        ),
      ),
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: isLocked ? onLockedTap : null,
        child: Stack(
          children: [
            chart,
            if (isLocked)
              Positioned(
                top: 10,
                right: 10,
                child: Icon(
                  Icons.lock_outline,
                  size: 16,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SummaryGrid extends StatelessWidget {
  final DhikrStats stats;
  final AppLanguage lang;
  const _SummaryGrid({required this.stats, required this.lang});

  @override
  Widget build(BuildContext context) {
    final items = [
      (
        icon: Icons.auto_awesome_outlined,
        label: S.t(lang, 'totalAllTime'),
        value: '${stats.totalAllTime}',
      ),
      (
        icon: Icons.local_fire_department_outlined,
        label: S.t(lang, 'currentStreakLabel'),
        value: '${stats.currentStreak} ${S.t(lang, 'daysUnit')}',
      ),
      (
        icon: Icons.military_tech_outlined,
        label: S.t(lang, 'longestStreakLabel'),
        value: '${stats.longestStreak} ${S.t(lang, 'daysUnit')}',
      ),
      (
        icon: Icons.event_available_outlined,
        label: S.t(lang, 'activeDaysLabel'),
        value: '${stats.activeDaysCount} ${S.t(lang, 'daysUnit')}',
      ),
    ];
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      childAspectRatio: 2.1,
      children: [
        for (final item in items)
          _SummaryTile(icon: item.icon, label: item.label, value: item.value),
      ],
    );
  }
}

class _SummaryTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _SummaryTile({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppTheme.gold.withAlpha(isDark ? 36 : 46),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 18, color: isDark ? AppTheme.gold : AppTheme.navy),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    value,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeekChangeBadge extends StatelessWidget {
  final double? percent;
  final AppLanguage lang;
  const _WeekChangeBadge({required this.percent, required this.lang});

  @override
  Widget build(BuildContext context) {
    final p = percent;
    if (p == null) return const SizedBox.shrink();
    final rounded = p.abs().round();
    final isUp = p > 0.5;
    final isFlat = p.abs() <= 0.5;
    final text = isFlat
        ? S.t(lang, 'weekChangeFlat')
        : S.t(lang, isUp ? 'weekChangeUp' : 'weekChangeDown', {'n': '$rounded'});
    final color = isFlat
        ? Theme.of(context).colorScheme.onSurfaceVariant
        : (isUp ? Colors.green[700]! : Colors.redAccent);
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!isFlat)
            Icon(isUp ? Icons.trending_up : Icons.trending_down, size: 16, color: color),
          if (!isFlat) const SizedBox(width: 4),
          Flexible(
            child: Text(
              text,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bar chart for the last 7 days, labelled with localized weekday
/// abbreviations under each bar.
class _DailyBarChart extends StatelessWidget {
  final List<int> values;
  final AppLanguage lang;
  const _DailyBarChart({required this.values, required this.lang});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final barColor = isDark ? AppTheme.gold : AppTheme.navy;
    final bounds = _axisBoundsFor(values);
    final now = DateTime.now();

    return BarChart(
      BarChartData(
        maxY: bounds.maxY,
        alignment: BarChartAlignment.spaceAround,
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipItem: (group, groupIndex, rod, rodIndex) =>
                BarTooltipItem('${rod.toY.round()}', const TextStyle(color: Colors.white)),
          ),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: _valueAxisTitles(context, bounds.interval),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 24,
              getTitlesWidget: (value, meta) {
                final i = value.toInt();
                if (i < 0 || i >= values.length) return const SizedBox.shrink();
                final date = now.subtract(Duration(days: values.length - 1 - i));
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    S.t(lang, 'wd_${date.weekday}'),
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        gridData: _gridFor(context, bounds.interval),
        barGroups: [
          for (var i = 0; i < values.length; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: values[i].toDouble(),
                  color: i == values.length - 1 ? AppTheme.gold : barColor,
                  width: 18,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Bar chart for the last 6 months, labelled with localized month
/// abbreviations under each bar.
class _MonthlyBarChart extends StatelessWidget {
  final List<int> values;
  final AppLanguage lang;
  /// Overrides the default dhikr navy/gold bars with a single fixed color
  /// (no per-bar "current" highlight) — used by the nafile monthly chart to
  /// match `_NafileWeeklyBarChart`'s own single-accent-color convention.
  final Color? barColorOverride;
  const _MonthlyBarChart({required this.values, required this.lang, this.barColorOverride});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final barColor = barColorOverride ?? (isDark ? AppTheme.gold : AppTheme.navy);
    final bounds = _axisBoundsFor(values);
    final now = DateTime.now();

    return BarChart(
      BarChartData(
        maxY: bounds.maxY,
        alignment: BarChartAlignment.spaceAround,
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipItem: (group, groupIndex, rod, rodIndex) =>
                BarTooltipItem('${rod.toY.round()}', const TextStyle(color: Colors.white)),
          ),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: _valueAxisTitles(context, bounds.interval),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 24,
              getTitlesWidget: (value, meta) {
                final i = value.toInt();
                if (i < 0 || i >= values.length) return const SizedBox.shrink();
                final monthsAgo = values.length - 1 - i;
                final target = DateTime(now.year, now.month - monthsAgo, 1);
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    S.t(lang, 'mo_${target.month}'),
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        gridData: _gridFor(context, bounds.interval),
        barGroups: [
          for (var i = 0; i < values.length; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: values[i].toDouble(),
                  color: barColorOverride != null
                      ? barColorOverride
                      : (i == values.length - 1 ? AppTheme.gold : barColor),
                  width: 18,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Bar chart for the last 8 rolling 7-day buckets (see
/// `DhikrRepository.weeklyTotalsSeries`) — each bar labelled with the date
/// its 7-day window ends on, matching the series' own grouping exactly;
/// the most recent (current) bucket's bar is highlighted gold.
class _SimpleBarChart extends StatelessWidget {
  final List<int> values;
  final AppLanguage lang;
  /// Overrides the default dhikr navy/gold bars with a single fixed color
  /// (no per-bar "current" highlight) — used by the nafile weekly chart to
  /// match `_NafileWeeklyBarChart`'s own single-accent-color convention.
  final Color? barColorOverride;
  const _SimpleBarChart({required this.values, required this.lang, this.barColorOverride});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final barColor = barColorOverride ?? (isDark ? AppTheme.gold : AppTheme.navy);
    final bounds = _axisBoundsFor(values);
    final now = DateTime.now();

    return BarChart(
      BarChartData(
        maxY: bounds.maxY,
        alignment: BarChartAlignment.spaceAround,
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipItem: (group, groupIndex, rod, rodIndex) =>
                BarTooltipItem('${rod.toY.round()}', const TextStyle(color: Colors.white)),
          ),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: _valueAxisTitles(context, bounds.interval),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 24,
              getTitlesWidget: (value, meta) {
                final i = value.toInt();
                if (i < 0 || i >= values.length) return const SizedBox.shrink();
                // Mirrors weeklyTotalsSeries' own bucketing: index i's
                // 7-day window ends `weeksAgo * 7` days before today.
                final weeksAgo = values.length - 1 - i;
                final endDate = now.subtract(Duration(days: weeksAgo * 7));
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    '${endDate.day} ${S.t(lang, 'mo_${endDate.month}')}',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 9),
                  ),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        gridData: _gridFor(context, bounds.interval),
        barGroups: [
          for (var i = 0; i < values.length; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: values[i].toDouble(),
                  color: barColorOverride != null
                      ? barColorOverride
                      : (i == values.length - 1 ? AppTheme.gold : barColor),
                  width: 20,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _TopDhikrsCard extends StatelessWidget {
  /// IMPORTANT: when [isLocked] is true, pass placeholder entries (see
  /// `utils/fake_stats.dart`'s `fakeRanking`, fed with real catalog ids —
  /// a dhikr's name isn't private, only how many times the user actually
  /// recited it is), not the real ranking — this card blurs it rather
  /// than dimming it, and blur alone doesn't hide numbers as completely
  /// as not rendering the real ones at all would.
  final List<MapEntry<String, int>> entries;
  final List<Dhikr> catalog;
  final AppLanguage lang;
  final bool isLocked;
  final VoidCallback? onLockedTap;
  const _TopDhikrsCard({
    required this.entries,
    required this.catalog,
    required this.lang,
    this.isLocked = false,
    this.onLockedTap,
  });

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            S.t(lang, 'noStatsYet'),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ),
      );
    }
    final maxVal = entries.first.value;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final barColor = isDark ? AppTheme.gold : AppTheme.navy;

    final list = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        children: [
          for (final entry in entries)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: _TopDhikrRow(
                dhikr: catalog.firstWhere(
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
                count: entry.value,
                fraction: maxVal == 0 ? 0 : entry.value / maxVal,
                color: barColor,
                lang: lang,
              ),
            ),
        ],
      ),
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: isLocked ? onLockedTap : null,
        child: Stack(
          children: [
            isLocked
                ? IgnorePointer(
                    child: ImageFiltered(
                      imageFilter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                      child: list,
                    ),
                  )
                : list,
            if (isLocked)
              Positioned(
                top: 10,
                right: 10,
                child: Icon(
                  Icons.lock_outline,
                  size: 16,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TopDhikrRow extends StatelessWidget {
  final Dhikr dhikr;
  final int count;
  final double fraction;
  final Color color;
  final AppLanguage lang;

  const _TopDhikrRow({
    required this.dhikr,
    required this.count,
    required this.fraction,
    required this.color,
    required this.lang,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                ContentTranslations.dhikrTransliteration(dhikr, lang),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
            const SizedBox(width: 8),
            Text('$count', style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: fraction.clamp(0, 1),
            minHeight: 7,
            backgroundColor: color.withAlpha(30),
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
      ],
    );
  }
}

/// Bar chart for the last 7 days' nafile (voluntary prayer) count — how
/// many distinct nafile prayers were marked done each day. Deliberately its
/// own blue (AppTheme.nafileAccent) rather than the dhikr charts' navy/gold,
/// matching the same color used for the nafile dot on the prayer calendar.
class _NafileWeeklyBarChart extends StatelessWidget {
  final List<int> values;
  final AppLanguage lang;
  const _NafileWeeklyBarChart({required this.values, required this.lang});

  @override
  Widget build(BuildContext context) {
    final bounds = _axisBoundsFor(values);
    final now = DateTime.now();

    return BarChart(
      BarChartData(
        maxY: bounds.maxY,
        alignment: BarChartAlignment.spaceAround,
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipItem: (group, groupIndex, rod, rodIndex) =>
                BarTooltipItem('${rod.toY.round()}', const TextStyle(color: Colors.white)),
          ),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: _valueAxisTitles(context, bounds.interval),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 24,
              getTitlesWidget: (value, meta) {
                final i = value.toInt();
                if (i < 0 || i >= values.length) return const SizedBox.shrink();
                final date = now.subtract(Duration(days: values.length - 1 - i));
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    S.t(lang, 'wd_${date.weekday}'),
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        gridData: _gridFor(context, bounds.interval),
        barGroups: [
          for (var i = 0; i < values.length; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: values[i].toDouble(),
                  color: AppTheme.nafileAccent,
                  width: 18,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Ranked list of which nafile prayers were actually prayed this week and
/// how many of the last 7 days each one was done — the nafile counterpart
/// of [_TopDhikrsCard], reusing the same row layout (name + count + bar)
/// and the same blur-when-locked treatment.
class _NafileBreakdownCard extends StatelessWidget {
  /// IMPORTANT: when [isLocked] is true, pass placeholder entries (see
  /// `utils/fake_stats.dart`'s `fakeRanking`, fed with real nafile prayer
  /// ids — a prayer's name isn't private, only how many times the user
  /// actually prayed it is), not the real breakdown.
  final List<MapEntry<String, int>> entries;
  final AppLanguage lang;
  final bool isLocked;
  final VoidCallback? onLockedTap;
  const _NafileBreakdownCard({
    required this.entries,
    required this.lang,
    this.isLocked = false,
    this.onLockedTap,
  });

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            S.t(lang, 'noNafileStatsYet'),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ),
      );
    }
    final maxVal = entries.first.value;

    final list = Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            S.t(lang, 'nafileMostPrayedTitle').toUpperCase(),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  letterSpacing: 0.4,
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 8),
          for (final entry in entries)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: _NafileBreakdownRow(
                name: nafilePrayers
                    .firstWhere(
                      (p) => p.id == entry.key,
                      orElse: () => NafilePrayer(
                        id: entry.key,
                        name: {'en': entry.key},
                        rekat: const {},
                        bestTime: const {},
                        description: const {},
                      ),
                    )
                    .localizedName(lang),
                countLabel: S.t(lang, 'timesUnit', {'n': '${entry.value}'}),
                fraction: maxVal == 0 ? 0 : entry.value / maxVal,
              ),
            ),
        ],
      ),
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: isLocked ? onLockedTap : null,
        child: Stack(
          children: [
            isLocked
                ? IgnorePointer(
                    child: ImageFiltered(
                      imageFilter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                      child: list,
                    ),
                  )
                : list,
            if (isLocked)
              Positioned(
                top: 10,
                right: 10,
                child: Icon(
                  Icons.lock_outline,
                  size: 16,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A single row in [_NafileBreakdownCard]: prayer name, a "{n}x" count, and
/// a proportional bar. Deliberately its own tiny widget rather than reusing
/// [_TopDhikrRow] — that row's name goes through
/// [ContentTranslations.dhikrTransliteration], which returns an empty
/// string in Arabic for any id it doesn't recognize as a real dhikr/name,
/// and a nafile id would never match. [name] here is already the fully
/// localized nafile name, so there's no translation lookup to go wrong.
class _NafileBreakdownRow extends StatelessWidget {
  final String name;
  final String countLabel;
  final double fraction;
  const _NafileBreakdownRow({
    required this.name,
    required this.countLabel,
    required this.fraction,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
            const SizedBox(width: 8),
            Text(countLabel, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: fraction.clamp(0, 1),
            minHeight: 7,
            backgroundColor: AppTheme.nafileAccent.withAlpha(30),
            valueColor: const AlwaysStoppedAnimation(AppTheme.nafileAccent),
          ),
        ),
      ],
    );
  }
}

/// GitHub-contribution-graph-style "year at a glance": one column per week
/// (Monday first), one row per weekday, each cell shaded by how many total
/// dhikr taps happened that day. A Support-unlocked perk like the PDF
/// export below — locked, it shows dimmed and unresponsive with a tap
/// nudging toward Settings → Support, same pattern as the PDF button.
class _YearlyHeatmapCard extends StatelessWidget {
  final AppLanguage lang;
  final bool isLocked;
  final DateTime gridStart;
  final DateTime today;
  /// IMPORTANT: when [isLocked] is true, pass a placeholder series (see
  /// `utils/fake_stats.dart`'s `fakeHeatmapSeries`), not the real one —
  /// this card blurs it rather than dimming it, and blur alone doesn't
  /// hide a shape/pattern as completely as not rendering the real data at
  /// all would.
  final List<int> series;
  final VoidCallback onLockedTap;
  /// l10n key for the header text; defaults to the dhikr heatmap's own
  /// title. The nafile heatmap passes its own key so it reads "Nafile
  /// year at a glance" instead.
  final String titleKey;
  /// Overrides the default gold/sage shading with a single fixed accent
  /// (no dark/light swap) — used by the nafile heatmap to match
  /// `_NafileWeeklyBarChart`'s own single-accent-color convention.
  final Color? accentColor;

  const _YearlyHeatmapCard({
    required this.lang,
    required this.isLocked,
    required this.gridStart,
    required this.today,
    required this.series,
    required this.onLockedTap,
    this.titleKey = 'yearlyHeatmapTitle',
    this.accentColor,
  });

  /// 5 shades of the brand accent (gold in dark mode, sage in light —
  /// sage reads better than navy against the light card since it still
  /// has some warmth against goldTint's neighboring warm page color)
  /// stepping from "no activity" (a faint neutral tile) up to "busiest
  /// day in this whole range", rather than a continuous scale, so the
  /// difference stays readable at this small cell size.
  Color _cellColor(BuildContext context, int count, int maxCount) {
    if (count <= 0 || maxCount <= 0) {
      return Theme.of(context).colorScheme.outlineVariant.withAlpha(46);
    }
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final base = accentColor ?? (isDark ? AppTheme.gold : AppTheme.sage);
    final ratio = count / maxCount;
    final alpha = ratio > 0.75
        ? 255
        : ratio > 0.5
            ? 190
            : ratio > 0.25
                ? 130
                : 80;
    return base.withAlpha(alpha);
  }

  @override
  Widget build(BuildContext context) {
    const cellSize = 12.0;
    const cellGap = 3.0;
    final weeks = (series.length / 7).ceil();
    final maxCount = series.isEmpty ? 0 : series.reduce((a, b) => a > b ? a : b);

    final columns = <Widget>[];
    for (var w = 0; w < weeks; w++) {
      final cells = <Widget>[];
      for (var d = 0; d < 7; d++) {
        final index = w * 7 + d;
        Widget cell = const SizedBox(width: cellSize, height: cellSize);
        if (index < series.length) {
          final date = gridStart.add(Duration(days: index));
          if (!date.isAfter(today)) {
            cell = Container(
              width: cellSize,
              height: cellSize,
              decoration: BoxDecoration(
                color: _cellColor(context, series[index], maxCount),
                borderRadius: BorderRadius.circular(3),
              ),
            );
          }
        }
        cells.add(Padding(padding: const EdgeInsets.only(bottom: cellGap), child: cell));
      }
      columns.add(Padding(
        padding: const EdgeInsets.only(right: cellGap),
        child: Column(children: cells),
      ));
    }

    final grid = SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      reverse: true, // opens scrolled to the most recent week (today)
      child: Row(children: columns),
    );

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: isLocked ? onLockedTap : null,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      S.t(lang, titleKey),
                      style: Theme.of(context)
                          .textTheme
                          .titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  if (isLocked)
                    Icon(
                      Icons.lock_outline,
                      size: 16,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                ],
              ),
              const SizedBox(height: 12),
              isLocked
                  ? IgnorePointer(
                      child: ImageFiltered(
                        imageFilter: ui.ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                        child: grid,
                      ),
                    )
                  : grid,
            ],
          ),
        ),
      ),
    );
  }
}

/// Premium "PDF rapor dışa aktar" butonu. Kilitliyken dokununca sadece bir
/// bilgi mesajı gösterir (satın alma akışı henüz bağlı değil — bkz.
/// [DhikrRepository.hasPremiumBeadSkins]); kilit açıkken rapor oluşturulup
/// native paylaşım sayfasına gönderilirken küçük bir yükleniyor göstergesi
/// gösterir.
class _PdfExportButton extends StatelessWidget {
  final bool isLocked;
  final bool isLoading;
  final String label;
  final VoidCallback onTap;

  const _PdfExportButton({
    required this.isLocked,
    required this.isLoading,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return OutlinedButton.icon(
      onPressed: isLoading ? null : onTap,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 14),
        side: BorderSide(color: isDark ? AppTheme.gold : AppTheme.navy),
      ),
      icon: isLoading
          ? SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: isDark ? AppTheme.gold : AppTheme.navy,
              ),
            )
          : Icon(
              isLocked ? Icons.lock_outline : Icons.picture_as_pdf_outlined,
              size: 18,
              color: isDark ? AppTheme.gold : AppTheme.navy,
            ),
      label: Text(
        label,
        style: TextStyle(
          color: isDark ? AppTheme.gold : AppTheme.navy,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
