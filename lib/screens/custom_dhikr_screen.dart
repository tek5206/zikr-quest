import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_language.dart';
import '../l10n/strings.dart';
import '../state/locale_provider.dart';
import '../state/providers.dart';
import 'counter_screen.dart';
import '../widgets/ltr_app_bar.dart';

/// Lets the user define their own dhikr/wird — a name/transliteration, an
/// optional Arabic text, a meaning, and a default target count. Saved
/// alongside the built-in catalog (see [DhikrRepository.customDhikrs]) and
/// shown everywhere the catalog is: the home list, search, favorites,
/// stats, and the "change dhikr" sheet.
class CustomDhikrScreen extends ConsumerStatefulWidget {
  const CustomDhikrScreen({super.key});

  @override
  ConsumerState<CustomDhikrScreen> createState() => _CustomDhikrScreenState();
}

class _CustomDhikrScreenState extends ConsumerState<CustomDhikrScreen> {
  final _arabicCtrl = TextEditingController();
  final _transliterationCtrl = TextEditingController();
  final _meaningCtrl = TextEditingController();
  final _targetCtrl = TextEditingController(text: '33');

  String? _transliterationError;
  String? _meaningError;
  String? _targetError;
  bool _saving = false;

  @override
  void dispose() {
    _arabicCtrl.dispose();
    _transliterationCtrl.dispose();
    _meaningCtrl.dispose();
    _targetCtrl.dispose();
    super.dispose();
  }

  Future<void> _create(AppLanguage lang) async {
    final transliteration = _transliterationCtrl.text.trim();
    final meaning = _meaningCtrl.text.trim();
    final target = int.tryParse(_targetCtrl.text.trim());
    setState(() {
      _transliterationError =
          transliteration.isEmpty ? S.t(lang, 'customDhikrTransliterationRequired') : null;
      _meaningError = meaning.isEmpty ? S.t(lang, 'customDhikrMeaningRequired') : null;
      _targetError =
          (target == null || target <= 0) ? S.t(lang, 'customDhikrTargetRequired') : null;
    });
    if (transliteration.isEmpty || meaning.isEmpty || target == null || target <= 0) return;

    setState(() => _saving = true);
    final dhikr = await ref.read(customDhikrsProvider.notifier).add(
          transliteration: transliteration,
          meaning: meaning,
          arabic: _arabicCtrl.text.trim(),
          defaultTarget: target,
        );
    if (!mounted) return;
    setState(() => _saving = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(S.t(lang, 'customDhikrCreated'))),
    );
    // Straight into the counter for the dhikr they just made, instead of
    // leaving them on this form — mirrors tapping a catalog card.
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => CounterScreen(dhikr: dhikr)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);

    return Scaffold(
      appBar: LtrAppBar(AppBar(title: Text(S.t(lang, 'createCustomDhikrTitle')))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              controller: _arabicCtrl,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              decoration: InputDecoration(
                labelText: S.t(lang, 'customDhikrArabicLabel'),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _transliterationCtrl,
              decoration: InputDecoration(
                labelText: S.t(lang, 'customDhikrTransliterationLabel'),
                border: const OutlineInputBorder(),
                errorText: _transliterationError,
              ),
              onChanged: (_) {
                if (_transliterationError != null) {
                  setState(() => _transliterationError = null);
                }
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _meaningCtrl,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: S.t(lang, 'customDhikrMeaningLabel'),
                border: const OutlineInputBorder(),
                errorText: _meaningError,
              ),
              onChanged: (_) {
                if (_meaningError != null) {
                  setState(() => _meaningError = null);
                }
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _targetCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: S.t(lang, 'customDhikrTargetLabel'),
                border: const OutlineInputBorder(),
                errorText: _targetError,
              ),
              onChanged: (_) {
                if (_targetError != null) {
                  setState(() => _targetError = null);
                }
              },
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : () => _create(lang),
              child: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(S.t(lang, 'createDhikrAction')),
            ),
          ],
        ),
      ),
    );
  }
}
