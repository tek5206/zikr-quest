import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/strings.dart';
import '../state/locale_provider.dart';
import '../widgets/legal_links_card.dart';

/// A plain-language note on what data the app keeps and where — not a
/// formal legal document, just an honest summary for the user — plus links
/// to the full, formal Privacy Policy and Terms of Use (hosted pages),
/// which is what actually gets submitted to the App Store / Play Store.
class PrivacyScreen extends ConsumerWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(languageProvider);
    return Scaffold(
      appBar: AppBar(title: Text(S.t(lang, 'privacy'))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _Section(title: S.t(lang, 'privacyLocalTitle'), body: S.t(lang, 'privacyLocalBody')),
          _Section(title: S.t(lang, 'privacyAccountTitle'), body: S.t(lang, 'privacyAccountBody')),
          _Section(title: S.t(lang, 'privacySharingTitle'), body: S.t(lang, 'privacySharingBody')),
          _Section(title: S.t(lang, 'privacyControlTitle'), body: S.t(lang, 'privacyControlBody')),
          const SizedBox(height: 4),
          LegalLinksCard(lang: lang),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final String body;
  const _Section({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(body, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
