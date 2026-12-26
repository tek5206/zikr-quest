import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_language.dart';
import '../l10n/strings.dart';
import '../models/prayer_settings.dart';
import '../services/prayer_time_calculator.dart';
import '../state/locale_provider.dart';
import '../state/prayer_times_providers.dart';
import '../widgets/ltr_app_bar.dart';
import 'city_picker_screen.dart';

/// City, calculation method, Asr school and the small corrections that make
/// calculated times line up with a particular mosque's timetable.
class PrayerSettingsScreen extends ConsumerWidget {
  const PrayerSettingsScreen({super.key});

  Future<void> _pickMethod(
    BuildContext context,
    WidgetRef ref,
    AppLanguage lang,
    PrayerConfig config,
  ) async {
    final automatic = automaticMethodFor(config.city.countryCode, languageCode: lang.code);
    // The sheet returns a record so that "automatic" (a null method) can be
    // told apart from dismissing it.
    final picked = await showModalBottomSheet<({PrayerMethod? method})>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.75),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.symmetric(vertical: 12),
            children: [
              ListTile(
                title: Text(S.t(lang, 'prayerAutomatic')),
                subtitle: Text(automatic.title),
                trailing: config.settings.method == null ? const Icon(Icons.check) : null,
                onTap: () => Navigator.of(ctx).pop((method: null)),
              ),
              const Divider(height: 1),
              for (final m in PrayerMethod.values)
                ListTile(
                  title: Text(m.title),
                  subtitle: Text(m.angles, textDirection: TextDirection.ltr),
                  trailing: config.settings.method == m ? const Icon(Icons.check) : null,
                  onTap: () => Navigator.of(ctx).pop((method: m)),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked == null) return;
    await ref
        .read(prayerSettingsProvider.notifier)
        .update(ref.read(prayerSettingsProvider).withMethod(picked.method));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    final settings = ref.watch(prayerSettingsProvider);
    final notifier = ref.read(prayerSettingsProvider.notifier);
    final config = ref.watch(prayerConfigProvider).valueOrNull;
    final countryName = config == null
        ? null
        : ref
            .watch(cityDirectoryProvider)
            .valueOrNull
            ?.countryName(config.city.countryCode, lang);
    final note = Theme.of(context)
        .textTheme
        .bodySmall
        ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant);

    return Scaffold(
      appBar: LtrAppBar(AppBar(title: Text(S.t(lang, 'prayerTimesTitle')))),
      body: config == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: [
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.location_city_outlined),
                        title: Text(S.t(lang, 'prayerCity')),
                        subtitle: Text(
                          countryName == null
                              ? config.city.name
                              : '${config.city.name}, $countryName',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(builder: (_) => const CityPickerScreen()),
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: const Icon(Icons.calculate_outlined),
                        title: Text(S.t(lang, 'prayerMethod')),
                        subtitle: Text(
                          settings.method == null
                              ? '${S.t(lang, 'prayerAutomatic')}: ${config.method.title}'
                              : config.method.title,
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _pickMethod(context, ref, lang, config),
                      ),
                    ],
                  ),
                ),
                if (config.diyanetEstimate)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                    child: Text(S.t(lang, 'prayerDiyanetNote'), style: note),
                  ),
                const SizedBox(height: 20),
                _SectionTitle(S.t(lang, 'prayerAsrSchool')),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      for (final hanafi in const [false, true])
                        ListTile(
                          title: Text(
                            S.t(lang, hanafi ? 'prayerAsrHanafi' : 'prayerAsrStandard'),
                          ),
                          trailing: config.hanafiAsr == hanafi ? const Icon(Icons.check) : null,
                          onTap: () => notifier.update(settings.withHanafiAsr(hanafi)),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _SectionTitle(S.t(lang, 'prayerCorrections')),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      for (final slot in PrayerSlot.values)
                        _Stepper(
                          label: S.t(lang, slot.labelKey),
                          value: settings.offsets[slot] ?? 0,
                          unit: S.t(lang, 'prayerMinutesUnit'),
                          limit: PrayerSettings.maxOffsetMinutes,
                          onChanged: (v) => notifier.update(settings.withOffset(slot, v)),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _SectionTitle(S.t(lang, 'prayerHijriDate')),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: _Stepper(
                    label: S.t(lang, 'prayerHijriCorrection'),
                    value: settings.hijriOffset,
                    unit: S.t(lang, 'prayerDaysUnit'),
                    limit: PrayerSettings.maxHijriOffset,
                    onChanged: (v) => notifier.update(settings.withHijriOffset(v)),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 16, 8, 0),
                  child: Text(S.t(lang, 'prayerDisclaimer'), style: note),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 12, 8, 0),
                  child: Text('${S.t(lang, 'prayerCityData')}: GeoNames (CC BY 4.0)', style: note),
                ),
              ],
            ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
        child: Text(
          text,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
      );
}

class _Stepper extends StatelessWidget {
  final String label;
  final int value;
  final String unit;
  final int limit;
  final ValueChanged<int> onChanged;

  const _Stepper({
    required this.label,
    required this.value,
    required this.unit,
    required this.limit,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 16, end: 4),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          IconButton(
            icon: const Icon(Icons.remove_circle_outline),
            tooltip: '$label −1',
            onPressed: value > -limit ? () => onChanged(value - 1) : null,
          ),
          SizedBox(
            width: 64,
            child: Text(
              '${value > 0 ? '+' : ''}$value $unit',
              textAlign: TextAlign.center,
              textDirection: TextDirection.ltr,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            tooltip: '$label +1',
            onPressed: value < limit ? () => onChanged(value + 1) : null,
          ),
        ],
      ),
    );
  }
}
