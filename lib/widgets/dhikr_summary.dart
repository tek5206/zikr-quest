import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_language.dart';
import '../l10n/content_translations.dart';
import '../l10n/strings.dart';
import '../models/dhikr.dart';
import '../models/dhikr_breakdown.dart';
import '../models/divine_name.dart';
import '../screens/counter_screen.dart';
import '../screens/stats_screen.dart';
import '../state/locale_provider.dart';
import '../state/providers.dart';
import '../state/stats_providers.dart';

/// Colors for the named dhikrs, in fixed order, plus one for "other". Each
/// set was checked for color-blind separation and contrast on the card it
/// sits on (white in light mode, AppTheme.navy in dark mode).
const _lightColors = [Color(0xFF1B7F5C), Color(0xFFD99200), Color(0xFF3E6FD1)];
const _darkColors = [Color(0xFF2C9F86), Color(0xFFC98F10), Color(0xFF7C8FF0)];
const _lightOther = Color(0xFF8B938F);
const _darkOther = Color(0xFF8FA39A);

/// The home dashboard's dhikr overview, one visual family of three parts:
///  - two rings, today and all time, showing which dhikrs the count is made
///    of, with a shared legend that also lists the exact numbers;
///  - the last dhikr, as a ring filling towards its target;
///  - the most recited dhikr, as bars for the last 7 days.
/// A dhikr keeps its color across all of them.
class DhikrSummary extends ConsumerWidget {
  const DhikrSummary({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    final stats = ref.watch(dhikrStatsProvider);
    final repo = ref.watch(dhikrRepositoryProvider);
    final byId = {
      for (final d in [...ref.watch(dhikrListProvider), ...divineNames.map((n) => n.toDhikr())])
        d.id: d,
    };

    if (stats.totalAllTime == 0) {
      return Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(S.t(lang, 'noDhikrYetLabel')),
        ),
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = isDark ? _darkColors : _lightColors;
    final otherColor = isDark ? _darkOther : _lightOther;
    final rows = buildDhikrBreakdown(today: stats.todayByDhikr, allTime: stats.allTimeByDhikr);
    Color colorOf(String? id) {
      final index = id == null ? -1 : rows.indexWhere((r) => r.dhikrId == id);
      return index < 0 ? otherColor : palette[index];
    }

    String nameOf(String? id) {
      final dhikr = byId[id];
      if (dhikr == null) return S.t(lang, 'otherDhikrs');
      final label = ContentTranslations.dhikrTransliteration(dhikr, lang);
      return label.isEmpty ? dhikr.arabic : label;
    }

    void openCounter(Dhikr dhikr) => Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => CounterScreen(dhikr: dhikr)));

    final last = byId[stats.lastActiveDhikrId];
    final mostId = stats.allTimeByDhikr.first.key;
    final most = byId[mostId];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _TotalRing(
                        caption: S.t(lang, 'todayDhikrTotalLabel'),
                        total: stats.todayTotal,
                        segments: [for (final r in rows) (r.today, colorOf(r.dhikrId))],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _TotalRing(
                        caption: S.t(lang, 'allTimeDhikrTotalLabel'),
                        total: stats.totalAllTime,
                        segments: [for (final r in rows) (r.total, colorOf(r.dhikrId))],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _LegendHeader(lang: lang),
                for (final r in rows)
                  _LegendRow(
                    lang: lang,
                    color: colorOf(r.dhikrId),
                    name: nameOf(r.dhikrId),
                    today: r.today,
                    total: r.total,
                    onTap: byId[r.dhikrId] == null ? null : () => openCounter(byId[r.dhikrId]!),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (last != null) ...[
                Expanded(
                  child: _FocusCard(
                    label: S.t(lang, 'lastDhikrLabel'),
                    name: nameOf(last.id),
                    footer: S.t(lang, 'continueDhikr'),
                    onTap: () => openCounter(last),
                    chart: _TargetRing(
                      count: stats.lastDhikrToday,
                      target: repo.customTargetFor(last.id) ?? last.defaultTarget,
                      color: colorOf(last.id),
                      semanticsLabel: S.t(lang, 'today'),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: _FocusCard(
                  label: S.t(lang, 'mostPulledDhikrLabel'),
                  name: nameOf(most?.id),
                  value: '${stats.allTimeByDhikr.first.value}',
                  footer: S.t(lang, 'last7Days'),
                  onTap: () => Navigator.of(context)
                      .push(MaterialPageRoute<void>(builder: (_) => const StatsScreen())),
                  chart: _WeekBars(
                    values: stats.mostPulledWeek,
                    color: colorOf(mostId),
                    semanticsLabel: S.t(lang, 'last7Days'),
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

Color _mutedText(BuildContext context) => Theme.of(context).brightness == Brightness.dark
    ? Colors.white70
    : Theme.of(context).colorScheme.onSurfaceVariant;

/// A ring split into colored parts, with the total in the middle.
class _TotalRing extends StatelessWidget {
  final String caption;
  final int total;
  final List<(int, Color)> segments;

  const _TotalRing({required this.caption, required this.total, required this.segments});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: '$caption: $total',
      excludeSemantics: true,
      child: Column(
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 124),
            child: _Ring(
              segments: [
                for (final (value, color) in segments)
                  if (value > 0) (value / total, color),
              ],
              child: Text(
                '$total',
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            caption,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(color: _mutedText(context)),
          ),
        ],
      ),
    );
  }
}

/// How far today's count of one dhikr is towards its target.
class _TargetRing extends StatelessWidget {
  final int count;
  final int target;
  final Color color;
  final String semanticsLabel;

  const _TargetRing({
    required this.count,
    required this.target,
    required this.color,
    required this.semanticsLabel,
  });

  @override
  Widget build(BuildContext context) {
    final progress = target <= 0 ? 0.0 : math.min(1.0, count / target);
    return Semantics(
      container: true,
      label: '$semanticsLabel: $count / $target',
      excludeSemantics: true,
      child: Center(
        child: SizedBox(
          width: 84,
          height: 84,
          child: _Ring(
            segments: [if (progress > 0) (progress, color)],
            child: Text.rich(
              TextSpan(
                text: '$count',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
                children: [
                  TextSpan(
                    text: '/$target',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: _mutedText(context),
                    ),
                  ),
                ],
              ),
              textDirection: TextDirection.ltr,
            ),
          ),
        ),
      ),
    );
  }
}

/// The shared ring shape: a faint full track with the parts drawn over it,
/// clockwise from the top. Shares are fractions of the full circle.
class _Ring extends StatelessWidget {
  final List<(double, Color)> segments;
  final Widget child;

  const _Ring({required this.segments, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AspectRatio(
      aspectRatio: 1,
      child: CustomPaint(
        painter: _RingPainter(
          segments: segments,
          track: isDark ? Colors.white12 : Colors.black.withAlpha(16),
        ),
        // The number stays inside the hole, however long it gets.
        child: FractionallySizedBox(
          widthFactor: 0.6,
          heightFactor: 0.6,
          child: FittedBox(fit: BoxFit.scaleDown, child: child),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final List<(double, Color)> segments;
  final Color track;

  const _RingPainter({required this.segments, required this.track});

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.12;
    final radius = (size.width - stroke) / 2;
    final rect = Rect.fromCircle(center: size.center(Offset.zero), radius: radius);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawCircle(rect.center, radius, paint..color = track);

    // A 2px gap keeps neighbouring parts apart without relying on color. A
    // part too small to survive the gap still gets a visible sliver.
    final gap = segments.length > 1 ? 2 / radius : 0.0;
    var start = -math.pi / 2;
    for (final (share, color) in segments) {
      final sweep = share * 2 * math.pi;
      canvas.drawArc(
        rect,
        start + gap / 2,
        math.max(sweep - gap, 0.02),
        false,
        paint..color = color,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.segments != segments || old.track != track;
}

/// Seven bars, oldest first; today's is solid and earlier days are lighter.
class _WeekBars extends StatelessWidget {
  final List<int> values;
  final Color color;
  final String semanticsLabel;

  const _WeekBars({required this.values, required this.color, required this.semanticsLabel});

  @override
  Widget build(BuildContext context) {
    const height = 84.0;
    final highest = values.fold(0, math.max);
    return Semantics(
      container: true,
      label: '$semanticsLabel: ${values.join(', ')}',
      excludeSemantics: true,
      child: SizedBox(
        height: height,
        // Left to right in Arabic too, like the statistics charts.
        child: Row(
          textDirection: TextDirection.ltr,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < values.length; i++)
              Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  // Empty days keep a stub, so the week always reads as seven.
                  height: highest == 0 ? 3 : math.max(3, height * values[i] / highest),
                  decoration: BoxDecoration(
                    color: i == values.length - 1 ? color : color.withAlpha(110),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

const _numberColumnWidth = 62.0;

class _LegendHeader extends StatelessWidget {
  final AppLanguage lang;
  const _LegendHeader({required this.lang});

  @override
  Widget build(BuildContext context) {
    final style =
        Theme.of(context).textTheme.labelSmall?.copyWith(color: _mutedText(context));
    return Row(
      children: [
        const Spacer(),
        for (final key in const ['today', 'total'])
          SizedBox(
            width: _numberColumnWidth,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerEnd,
              child: Text(S.t(lang, key), style: style),
            ),
          ),
      ],
    );
  }
}

class _LegendRow extends StatelessWidget {
  final AppLanguage lang;
  final Color color;
  final String name;
  final int today;
  final int total;
  final VoidCallback? onTap;

  const _LegendRow({
    required this.lang,
    required this.color,
    required this.name,
    required this.today,
    required this.total,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      // The columns only make sense by eye, so say which number is which.
      child: Semantics(
        label: '$name, ${S.t(lang, 'today')}: $today, ${S.t(lang, 'total')}: $total',
        excludeSemantics: true,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(name, maxLines: 2, overflow: TextOverflow.ellipsis, style: style),
              ),
              for (final value in [today, total])
                SizedBox(
                  width: _numberColumnWidth,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerEnd,
                    child: Text('$value', style: style?.copyWith(fontWeight: FontWeight.w700)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One dhikr with its own small chart; the two sit side by side.
class _FocusCard extends StatelessWidget {
  final String label;
  final String name;

  /// Kept apart from [name] so a long name can't push it out of sight.
  final String? value;
  final Widget chart;
  final String footer;
  final VoidCallback onTap;

  const _FocusCard({
    required this.label,
    required this.name,
    this.value,
    required this.chart,
    required this.footer,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = _mutedText(context);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(label, style: text.labelMedium?.copyWith(color: muted)),
              const SizedBox(height: 2),
              Text(
                name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              if (value != null) Text(value!, style: text.bodyMedium?.copyWith(color: muted)),
              // Pushes the charts of both cards to the same line when one
              // name wraps and the other doesn't.
              const Spacer(),
              const SizedBox(height: 12),
              chart,
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      footer,
                      textAlign: TextAlign.center,
                      style: text.labelMedium?.copyWith(color: muted),
                    ),
                  ),
                  Icon(Icons.chevron_right, size: 16, color: muted),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
