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
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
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
    return ListTile(
      leading: const Icon(Icons.notification_important_outlined, color: Colors.redAccent),
      title: Text(prayer?.localizedName(lang) ?? vakitId),
      subtitle: Text(
        S.t(lang, 'prayerMissedLabel'),
        style: const TextStyle(color: Colors.redAccent),
      ),
      trailing: FilledButton.tonal(
        onPressed: () async {
          final repo = ref.read(dhikrRepositoryProvider);
          await repo.setQadaDone(date, vakitId, true);
          // ignore: unused_result
          ref.invalidate(pendingQadaCountProvider);
          // ignore: unused_result
          ref.invalidate(pendingQadaRecordsProvider);
        },
        child: Text(S.t(lang, 'qadaLabel')),
      ),
    );
  }
}
