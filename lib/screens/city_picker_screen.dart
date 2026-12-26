import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/strings.dart';
import '../models/prayer_settings.dart';
import '../state/locale_provider.dart';
import '../state/prayer_times_providers.dart';
import '../widgets/ltr_app_bar.dart';

/// Picks the city prayer times are calculated for, from the bundled list.
class CityPickerScreen extends ConsumerStatefulWidget {
  const CityPickerScreen({super.key});

  @override
  ConsumerState<CityPickerScreen> createState() => _CityPickerScreenState();
}

class _CityPickerScreenState extends ConsumerState<CityPickerScreen> {
  String _query = '';

  Future<void> _select(PrayerCity city) async {
    final notifier = ref.read(prayerSettingsProvider.notifier);
    await notifier.update(ref.read(prayerSettingsProvider).withCity(city));
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final directory = ref.watch(cityDirectoryProvider);
    final current = ref.watch(prayerCityProvider).valueOrNull;

    return Scaffold(
      appBar: LtrAppBar(AppBar(title: Text(S.t(lang, 'prayerChooseCity')))),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              autofocus: true,
              autocorrect: false,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: S.t(lang, 'prayerCitySearchHint'),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
          Expanded(
            child: directory.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => Center(child: Text(S.t(lang, 'prayerCityListError'))),
              data: (cities) {
                final searching = _query.trim().isNotEmpty;
                final results =
                    searching ? cities.search(_query) : [if (current != null) current];
                if (searching && results.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      S.t(lang, 'prayerCityNotFound'),
                      textAlign: TextAlign.center,
                    ),
                  );
                }
                return ListView.builder(
                  itemCount: results.length,
                  itemBuilder: (context, i) => ListTile(
                    leading: const Icon(Icons.location_on_outlined),
                    title: Text(results[i].name),
                    subtitle: Text(cities.countryName(results[i].countryCode, lang)),
                    onTap: () => _select(results[i]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
