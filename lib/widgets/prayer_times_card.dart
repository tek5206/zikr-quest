import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_language.dart';
import '../l10n/content_translations.dart';
import '../l10n/strings.dart';
import '../models/dhikr.dart';
import '../models/prayer_settings.dart';
import '../screens/city_picker_screen.dart';
import '../screens/counter_screen.dart';
import '../screens/prayer_settings_screen.dart';
import '../screens/prayer_tracker_screen.dart';
import '../state/locale_provider.dart';
import '../state/prayer_times_providers.dart';
import '../state/providers.dart';
import '../state/stats_providers.dart';
import '../theme/app_theme.dart';

/// "14:05", or "2:05" on devices set to a 12-hour clock ("2:05 PM" with
/// [withPeriod]; the six-column row has no room for it, and there the
/// prayer's name already says which half of the day is meant).
String formatPrayerTime(DateTime time, {required bool use24Hour, bool withPeriod = false}) {
  final minute = time.minute.toString().padLeft(2, '0');
  if (use24Hour) return '${time.hour.toString().padLeft(2, '0')}:$minute';
  final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
  final period = withPeriod ? (time.hour < 12 ? ' AM' : ' PM') : '';
  return '$hour:$minute$period';
}

String formatMinutesLeft(AppLanguage lang, int minutes) {
  final h = minutes ~/ 60;
  final m = minutes % 60;
  if (h == 0) return S.t(lang, 'durationMinutes', {'m': '$m'});
  if (m == 0) return S.t(lang, 'durationHours', {'h': '$h'});
  return S.t(lang, 'durationHoursMinutes', {'h': '$h', 'm': '$m'});
}

/// Today's prayer times on the home dashboard: what's next and how long is
/// left, the day's six entries, and the way into the prayer tracker and the
/// after-prayer tasbihat.
class PrayerTimesCard extends ConsumerStatefulWidget {
  const PrayerTimesCard({super.key});

  @override
  ConsumerState<PrayerTimesCard> createState() => _PrayerTimesCardState();
}

class _PrayerTimesCardState extends ConsumerState<PrayerTimesCard> with WidgetsBindingObserver {
  static const _muted = Color(0xFFCFE0D3);
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scheduleTick();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _tick?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || !mounted) return;
    // Timers stall in the background, so catch up immediately.
    setState(() {});
    _rollStatsDay();
    _scheduleTick();
  }

  /// Rebuilds at the start of every minute: nothing here shows seconds.
  void _scheduleTick() {
    _tick?.cancel();
    final now = ref.read(clockProvider)();
    final untilNextMinute =
        Duration(seconds: 60 - now.second) - Duration(milliseconds: now.millisecond);
    _tick = Timer(untilNextMinute, () {
      if (!mounted) return;
      setState(() {});
      _rollStatsDay();
      _scheduleTick();
    });
  }

  /// Tells the dhikr stats below this card when a new day has begun.
  void _rollStatsDay() {
    final now = ref.read(clockProvider)().toLocal();
    final day = DateTime(now.year, now.month, now.day);
    if (ref.read(statsDayProvider) != day) ref.read(statsDayProvider.notifier).state = day;
  }

  void _push(Widget screen) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final config = ref.watch(prayerConfigProvider);
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
      decoration: BoxDecoration(
        color: AppTheme.navy,
        borderRadius: BorderRadius.circular(18),
      ),
      // Its own Material, or ink from the buttons would paint behind the
      // card's fill and never be seen.
      child: Material(
        type: MaterialType.transparency,
        child: config.when(
          skipLoadingOnReload: true,
          data: (c) => _content(context, lang, c),
          loading: () => const SizedBox(
            height: 220,
            child: Center(child: CircularProgressIndicator(color: AppTheme.gold)),
          ),
          error: (_, __) => _unavailable(lang),
        ),
      ),
    );
  }

  Widget _unavailable(AppLanguage lang) => ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.location_city, color: AppTheme.gold),
        title: Text(
          S.t(lang, 'prayerChooseCity'),
          style: const TextStyle(color: Colors.white),
        ),
        onTap: () => _push(const CityPickerScreen()),
      );

  Widget _content(BuildContext context, AppLanguage lang, PrayerConfig config) {
    final now = ref.read(clockProvider)();
    final moment = config.momentAt(now);
    final hijri = config.hijriAt(now);
    final use24Hour = MediaQuery.alwaysUse24HourFormatOf(context);
    final nextName = S.t(lang, moment.next.labelKey);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => _push(const CityPickerScreen()),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 44),
                  child: Row(
                    children: [
                      const Icon(Icons.location_on_outlined, size: 18, color: _muted),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          config.city.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Colors.white, fontSize: 14),
                        ),
                      ),
                      const Icon(Icons.expand_more, size: 18, color: _muted),
                    ],
                  ),
                ),
              ),
            ),
            if (hijri != null)
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerEnd,
                  child: Text(
                    '${hijri.day} ${S.t(lang, hijri.monthKey)} ${hijri.year}',
                    style: const TextStyle(color: _muted, fontSize: 13),
                  ),
                ),
              ),
          ],
        ),
        if (!config.cityConfirmed)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              S.t(lang, 'prayerCityGuessed'),
              style: const TextStyle(color: AppTheme.gold, fontSize: 12),
            ),
          ),
        const SizedBox(height: 6),
        Text(
          S.t(lang, 'prayerTimeLeft', {'prayer': nextName}),
          style: const TextStyle(color: _muted, fontSize: 14),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  formatMinutesLeft(lang, moment.minutesLeft),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 36,
                    height: 1.25,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Padding(
              padding: const EdgeInsets.only(bottom: 5),
              child: Text(
                formatPrayerTime(config.inCity(moment.nextStart),
                    use24Hour: use24Hour, withPeriod: true),
                style: const TextStyle(
                  color: AppTheme.gold,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(2),
          child: LinearProgressIndicator(
            value: moment.progress,
            minHeight: 4,
            color: AppTheme.gold,
            backgroundColor: Colors.white24,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            for (final slot in PrayerSlot.values)
              Expanded(
                child: _SlotCell(
                  name: S.t(lang, slot.labelKey),
                  time: formatPrayerTime(config.inCity(moment.today[slot]), use24Hour: use24Hour),
                  isCurrent: slot == moment.current,
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        // Equal heights even when only one label wraps.
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _CardButton(
                  icon: Icons.calendar_month_outlined,
                  label: S.t(lang, 'prayerTrackerShort'),
                  foreground: Colors.white,
                  border: AppTheme.sage,
                  onTap: () => _push(const PrayerTrackerScreen()),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _CardButton(
                  icon: Icons.auto_awesome,
                  label: S.t(lang, 'tasbihatTitle'),
                  foreground: AppTheme.navy,
                  background: AppTheme.goldTint,
                  onTap: () => showModalBottomSheet<void>(
                    context: context,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                    ),
                    builder: (_) => const TasbihatSheet(),
                  ),
                ),
              ),
            ],
          ),
        ),
        InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => _push(const PrayerSettingsScreen()),
          child: Container(
            constraints: const BoxConstraints(minHeight: 40),
            alignment: Alignment.center,
            child: Text(
              '${config.method.title}'
              '${config.approximate ? ' (${S.t(lang, 'prayerApproximate')})' : ''}'
              ' · ${S.t(lang, 'prayerChange')}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: _muted, fontSize: 12),
            ),
          ),
        ),
      ],
    );
  }
}

class _SlotCell extends StatelessWidget {
  final String name;
  final String time;
  final bool isCurrent;

  const _SlotCell({required this.name, required this.time, required this.isCurrent});

  @override
  Widget build(BuildContext context) {
    final color = isCurrent ? AppTheme.charcoalNavy : Colors.white;
    return Semantics(
      selected: isCurrent,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
        decoration: BoxDecoration(
          color: isCurrent ? AppTheme.gold : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                name,
                style: TextStyle(
                  fontSize: 12,
                  color: isCurrent ? color : _PrayerTimesCardState._muted,
                ),
              ),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                time,
                style: TextStyle(fontSize: 14, color: color, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color foreground;
  final Color? background;
  final Color? border;
  final VoidCallback onTap;

  const _CardButton({
    required this.icon,
    required this.label,
    required this.foreground,
    required this.onTap,
    this.background,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background ?? Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: border == null ? BorderSide.none : BorderSide(color: border!),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 46),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: foreground),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: foreground, fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The dhikr said after each prayer, in order, each opening its counter.
class TasbihatSheet extends ConsumerStatefulWidget {
  const TasbihatSheet({super.key});

  static const dhikrIds = ['subhanallah', 'elhamdulillah', 'allahuekber'];

  @override
  ConsumerState<TasbihatSheet> createState() => _TasbihatSheetState();
}

class _TasbihatSheetState extends ConsumerState<TasbihatSheet> {
  Future<void> _open(Dhikr dhikr) async {
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => CounterScreen(dhikr: dhikr)));
    // Back from the counter: today's totals below have moved on.
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final repo = ref.watch(dhikrRepositoryProvider);
    final dhikrs = [
      for (final id in TasbihatSheet.dhikrIds) builtInDhikrs.firstWhere((d) => d.id == id),
    ];
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(S.t(lang, 'tasbihatTitle'), style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            for (final d in dhikrs)
              ListTile(
                title: Text(_label(d, lang)),
                subtitle: Text('${S.t(lang, 'today')}: ${repo.todayFor(d.id)}'),
                trailing: Text(
                  '×${repo.customTargetFor(d.id) ?? d.defaultTarget}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                onTap: () => _open(d),
              ),
          ],
        ),
      ),
    );
  }

  String _label(Dhikr d, AppLanguage lang) {
    final label = ContentTranslations.dhikrTransliteration(d, lang);
    return label.isEmpty ? d.arabic : label;
  }
}
