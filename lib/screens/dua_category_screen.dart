import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../l10n/app_language.dart';
import '../l10n/strings.dart';
import '../models/dua.dart';
import '../state/locale_provider.dart';

/// Lists the duas in one category, with their Arabic text, transliteration,
/// meaning, and source (which verse, hadith collection, or prophet it comes
/// from). The speaker icon reads the meaning and source aloud.
class DuaCategoryScreen extends ConsumerStatefulWidget {
  final DuaCategory category;
  const DuaCategoryScreen({super.key, required this.category});

  @override
  ConsumerState<DuaCategoryScreen> createState() => _DuaCategoryScreenState();
}

class _DuaCategoryScreenState extends ConsumerState<DuaCategoryScreen> {
  late final FlutterTts _tts;
  String? _speakingId;

  @override
  void initState() {
    super.initState();
    _tts = FlutterTts();
    _tts.setLanguage('en-US');
    _tts.setSpeechRate(0.46);
    _tts.setCompletionHandler(() {
      if (mounted) setState(() => _speakingId = null);
    });
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  Future<void> _speak(Dua dua) async {
    if (_speakingId == dua.id) {
      await _tts.stop();
      setState(() => _speakingId = null);
      return;
    }
    await _tts.stop();
    setState(() => _speakingId = dua.id);
    final lang = ref.read(languageProvider);
    final parts = [
      dua.transliteration,
      dua.meaning,
      S.t(lang, 'sourceLabel', {'source': dua.source}),
      if (dua.note != null) dua.note!,
    ];
    await _tts.speak(parts.join('. '));
  }

  @override
  Widget build(BuildContext context) {
    final items = duasFor(widget.category);
    final lang = ref.watch(languageProvider);
    return Scaffold(
      appBar: AppBar(title: Text(widget.category.localizedLabel(lang))),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) => _DuaCard(
          dua: items[index],
          isSpeaking: _speakingId == items[index].id,
          onSpeak: () => _speak(items[index]),
          lang: lang,
        ),
      ),
    );
  }
}

class _DuaCard extends StatelessWidget {
  final Dua dua;
  final bool isSpeaking;
  final VoidCallback onSpeak;
  final AppLanguage lang;

  const _DuaCard({
    required this.dua,
    required this.isSpeaking,
    required this.onSpeak,
    required this.lang,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Material(
                  color: isSpeaking ? scheme.primaryContainer : Colors.transparent,
                  shape: const CircleBorder(),
                  child: IconButton(
                    tooltip: S.t(lang, 'readAloud'),
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                    icon: Icon(
                      isSpeaking ? Icons.volume_up : Icons.volume_up_outlined,
                      size: 18,
                      color: isSpeaking ? scheme.primary : scheme.onSurfaceVariant,
                    ),
                    onPressed: onSpeak,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    dua.arabic,
                    textAlign: TextAlign.right,
                    textDirection: TextDirection.rtl,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          height: 1.6,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              dua.transliteration,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontStyle: FontStyle.italic,
                  ),
            ),
            const SizedBox(height: 6),
            Text(dua.meaning, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.menu_book_outlined, size: 14, color: scheme.primary),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    dua.source,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              ],
            ),
            if (dua.note != null) ...[
              const SizedBox(height: 4),
              Text(
                dua.note!,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
