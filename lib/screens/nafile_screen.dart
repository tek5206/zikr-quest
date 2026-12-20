import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/nafile_translations.dart';
import '../l10n/strings.dart';
import '../state/locale_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/menu_button.dart';

/// Lists the common voluntary (nafile) prayers — name, rak'ah count, usual
/// time window, and a short note on each — as simple expandable cards. This
/// replaces the old bottom-nav "Settings" tab; Settings itself moved behind
/// the hamburger menu in [MainShell]'s app bar.
class NafileScreen extends ConsumerStatefulWidget {
  const NafileScreen({super.key});

  @override
  ConsumerState<NafileScreen> createState() => _NafileScreenState();
}

class _NafileScreenState extends ConsumerState<NafileScreen> {
  final Set<String> _expanded = {};

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    return Scaffold(
      appBar: AppBar(
        leading: const MenuButton(),
        title: Text(S.t(lang, 'nafileTitle')),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, AppTheme.navBarClearance),
        itemCount: nafilePrayers.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final prayer = nafilePrayers[index];
          final isExpanded = _expanded.contains(prayer.id);
          return Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => setState(() {
                if (isExpanded) {
                  _expanded.remove(prayer.id);
                } else {
                  _expanded.add(prayer.id);
                }
              }),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            prayer.localizedName(lang),
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        Icon(
                          isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                          color: AppTheme.ochre,
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      prayer.localizedRekat(lang),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    AnimatedCrossFade(
                      duration: const Duration(milliseconds: 180),
                      crossFadeState:
                          isExpanded ? CrossFadeState.showFirst : CrossFadeState.showSecond,
                      firstChild: Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(Icons.schedule, size: 16, color: AppTheme.sage),
                                const SizedBox(width: 6),
                                Expanded(child: Text(prayer.localizedBestTime(lang))),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(prayer.localizedDescription(lang)),
                          ],
                        ),
                      ),
                      secondChild: const SizedBox(width: double.infinity),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
