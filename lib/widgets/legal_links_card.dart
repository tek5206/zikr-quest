import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../constants/legal_links.dart';
import '../l10n/app_language.dart';
import '../l10n/strings.dart';
import '../theme/app_theme.dart';

/// Opens [url] in the device's default browser; shows a snackbar instead of
/// failing silently if nothing can handle it (offline, no browser, etc.).
Future<void> openLegalLink(BuildContext context, String url, AppLanguage lang) async {
  final uri = Uri.parse(url);
  bool opened;
  try {
    opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    opened = false;
  }
  if (!opened && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(S.t(lang, 'legalLinkOpenError'))),
    );
  }
}

/// A small card of rows linking to the full, hosted Privacy Policy, Terms of
/// Use and Contact page — the formal documents submitted to the App Store /
/// Play Store, as opposed to the plain-language summary shown elsewhere on
/// the same screen. Used from both the Privacy screen and the About screen,
/// so the three links only need to be written once.
class LegalLinksCard extends StatelessWidget {
  final AppLanguage lang;
  final bool showPrivacyPolicy;
  final bool showTerms;
  final bool showContact;

  const LegalLinksCard({
    super.key,
    required this.lang,
    this.showPrivacyPolicy = true,
    this.showTerms = true,
    this.showContact = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // This card's background follows the theme (plain Card, no fixed
    // color), so a hardcoded navy icon — fine on a light card — nearly
    // disappeared once the card itself went dark.
    final iconColor = isDark ? AppTheme.gold : AppTheme.navy;
    final rows = <Widget>[];
    void addRow(IconData icon, String titleKey, String url) {
      if (rows.isNotEmpty) rows.add(const Divider(height: 1));
      rows.add(
        ListTile(
          leading: Icon(icon, color: iconColor),
          title: Text(S.t(lang, titleKey)),
          trailing: const Icon(Icons.open_in_new, size: 18),
          onTap: () => openLegalLink(context, url, lang),
        ),
      );
    }

    if (showPrivacyPolicy) {
      addRow(Icons.privacy_tip_outlined, 'privacyPolicyLink', LegalLinks.privacyPolicy);
    }
    if (showTerms) {
      addRow(Icons.description_outlined, 'termsOfUseLink', LegalLinks.termsOfUse);
    }
    if (showContact) {
      addRow(Icons.mail_outline, 'contactSupportLink', LegalLinks.contact);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          S.t(lang, 'legalLinksTitle'),
          style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Card(
          margin: EdgeInsets.zero,
          child: Column(children: rows),
        ),
      ],
    );
  }
}
