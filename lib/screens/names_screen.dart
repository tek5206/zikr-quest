import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../models/divine_name.dart';
import 'counter_screen.dart';

/// Shows the 99 Names of Allah (Al-Asma al-Husna) with their Arabic script,
/// transliteration, meaning, a short explanation, and their classical
/// Abjad (ebced) value. The speaker icon next to a name reads its meaning
/// aloud; tapping the rest of the card opens the counter so the user can
/// recite that name as many times as its Abjad value.
class NamesScreen extends StatefulWidget {
  const NamesScreen({super.key});

  @override
  State<NamesScreen> createState() => _NamesScreenState();
}

class _NamesScreenState extends State<NamesScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  late final FlutterTts _tts;
  int? _speakingNumber;

  @override
  void initState() {
    super.initState();
    _tts = FlutterTts();
    _tts.setLanguage('en-US');
    _tts.setSpeechRate(0.46);
    _tts.setCompletionHandler(() {
      if (mounted) setState(() => _speakingNumber = null);
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _tts.stop();
    super.dispose();
  }

  Future<void> _speak(DivineName name) async {
    if (_speakingNumber == name.number) {
      await _tts.stop();
      setState(() => _speakingNumber = null);
      return;
    }
    await _tts.stop();
    setState(() => _speakingNumber = name.number);
    await _tts.speak('${name.transliteration}. ${name.meaning}. ${name.description}');
  }

  List<DivineName> get _filtered {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return divineNames;
    return divineNames.where((n) {
      return n.transliteration.toLowerCase().contains(q) ||
          n.meaning.toLowerCase().contains(q) ||
          n.description.toLowerCase().contains(q) ||
          '${n.number}' == q;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final results = _filtered;
    return Scaffold(
      appBar: AppBar(title: const Text('99 Names of Allah')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Search a name or meaning…',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => setState(() {
                          _searchCtrl.clear();
                          _query = '';
                        }),
                      ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                isDense: true,
              ),
            ),
          ),
          Expanded(
            child: results.isEmpty
                ? const Center(child: Text('No matching name found'))
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: results.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final name = results[index];
                      return _NameCard(
                        name: name,
                        isSpeaking: _speakingNumber == name.number,
                        onSpeak: () => _speak(name),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _NameCard extends StatelessWidget {
  final DivineName name;
  final bool isSpeaking;
  final VoidCallback onSpeak;

  const _NameCard({
    required this.name,
    required this.isSpeaking,
    required this.onSpeak,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => CounterScreen(dhikr: name.toDhikr())),
          );
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: scheme.primaryContainer,
                child: Text(
                  '${name.number}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Material(
                          color: isSpeaking ? scheme.primaryContainer : Colors.transparent,
                          shape: const CircleBorder(),
                          child: IconButton(
                            tooltip: 'Read meaning aloud',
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
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            name.transliteration,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        Text(
                          name.arabic,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                          textDirection: TextDirection.rtl,
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      name.meaning,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: scheme.primary,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      name.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.tag, size: 13, color: scheme.onSurfaceVariant),
                        const SizedBox(width: 2),
                        Text(
                          'Ebced ${name.abjadValue}',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                        ),
                        const SizedBox(width: 10),
                        Icon(Icons.auto_awesome, size: 13, color: scheme.onSurfaceVariant),
                        const SizedBox(width: 2),
                        Text(
                          'Tap to recite ${name.abjadValue} times',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
