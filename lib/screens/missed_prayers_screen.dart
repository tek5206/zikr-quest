import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_language.dart';
import '../l10n/nafile_translations.dart';
import '../l10n/strings.dart';
import '../state/locale_provider.dart';
import '../state/profile_providers.dart';
import '../state/providers.dart';
import '../theme/app_theme.dart';
import '../widgets/ltr_app_bar.dart';

/// The detail view behind the home dashboard's kaza reminder banner: every
/// still-outstanding missed prayer, grouped by the day it was missed, with
/// a one-tap way to mark each one's qada (make-up) done right from here —
/// so this screen is a worklist, not just a report.
class MissedPrayersScreen extends ConsumerWidget {
  const MissedPrayersScreen({super.key});

  NafilePrayer? _vakitById(String id) {
    for (final p in vakitPrayers) {
      if (p.id == id) return p;
    }
    return null;
  }

  String _fullDateLabel(AppLanguage lang, DateTime date) =>
      '${S.t(lang, 'wd_${date.weekday}')}, ${date.day} ${S.t(lang, 'mo_${date.month}')} ${date.year}';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    final records = ref.watch(pendingQadaRecordsProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Group consecutive same-date records together without losing the
    // newest-first order the provider already returns them in.
    final grouped = <DateTime, List<({DateTime date, String vakitId})>>{};
    for (final r in records) {
      grouped.putIfAbsent(r.date, () => []).add(r);
    }
    final dates = grouped.keys.toList();

    return Scaffold(
      appBar: LtrAppBar(AppBar(title: Text(S.t(lang, 'missedPrayersTitle')))),
      body: records.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.task_alt_rounded, size: 48, color: AppTheme.sage),
                    const SizedBox(height: 12),
                    Text(
                      S.t(lang, 'noMissedPrayersLabel'),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: isDark ? Colors.white70 : AppTheme.charcoalNavy.withAlpha(190),
                          ),
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, AppTheme.navBarClearance),
              itemCount: dates.length,
              itemBuilder: (context, i) {
                final date = dates[i];
                final dayRecords = grouped[date]!;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _fullDateLabel(lang, date),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: isDark ? Colors.white : AppTheme.charcoalNavy,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Card(
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          children: [
                            for (var j = 0; j < dayRecords.length; j++) ...[
                              if (j > 0) const Divider(height: 1),
                              _MissedRow(
                                lang: lang,
                                date: dayRecords[j].date,
                                vakitId: dayRecords[j].vakitId,
                                prayer: _vakitById(dayRecords[j].vakitId),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

class _MissedRow extends ConsumerWidget {
  final AppLanguage lang;
  final DateTime date;
  final String vakitId;
  final NafilePrayer? prayer;

  const _MissedRow({
    required this.lang,
    required this.date,
    required this.vakitId,
    required this.prayer,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // A plain ListTile's title/trailing share one Row with no size cap on
    // either side — a long button label (English's "Qada (make-up) done")
    // ends up demanding most of the width, squeezing the prayer name's
    // column down until it wraps letter by letter. Laying this out by hand
    // instead: the name column gets Expanded (so it always has the room it
    // needs), and the button gets a fixed, two-line-capable width of its
    // own rather than fighting the title for space.
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: Colors.redAccent.withAlpha(36),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.notification_important_rounded, color: Colors.redAccent, size: 17),
          ),
          const SizedBox(width: 12),
          // Just the prayer name now — the red icon badge and the whole
          // screen being titled "Missed Prayers" already say what every row
          // here is, so a repeated "Missed" label under each one was just
          // noise.
          Expanded(
            child: Text(
              prayer?.localizedName(lang) ?? vakitId,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
          ),
          const SizedBox(width: 10),
          // A slim outlined button rather than a solid filled one — the
          // tonal fill came out as a heavy, fully-saturated gold block that
          // dominated the row; an outline keeps the same gold "this marks
          // qada" meaning (matching the calendar legend) without the visual
          // weight.
          SizedBox(
            width: 92,
            height: 32,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.gold,
                side: BorderSide(color: AppTheme.gold.withAlpha(150)),
                padding: const EdgeInsets.symmetric(horizontal: 6),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () async {
                final repo = ref.read(dhikrRepositoryProvider);
                await repo.setQadaDone(date, vakitId, true);
                // ignore: unused_result
                ref.invalidate(pendingQadaCountProvider);
                // ignore: unused_result
                ref.invalidate(pendingQadaRecordsProvider);
              },
              child: Text(
                S.t(lang, 'qadaLabel'),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
