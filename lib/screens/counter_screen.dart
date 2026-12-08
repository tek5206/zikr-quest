import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../models/app_badge.dart';
import '../models/dhikr.dart';
import '../state/profile_providers.dart';
import '../state/providers.dart';
import '../widgets/progress_ring.dart';

/// Background gradient shown behind the counter, themed per dhikr.
List<Color> _backgroundGradientFor(String dhikrId) {
  switch (dhikrId) {
    case 'estagfirullah':
      return const [Color(0xFF0D1B2A), Color(0xFF1B263B)]; // night
    case 'subhanallah':
      return const [Color(0xFF2C5F8A), Color(0xFF8ECAE6)]; // sky
    case 'elhamdulillah':
      return const [Color(0xFFB85C00), Color(0xFFFFB703)]; // sunrise
    case 'allahuekber':
      return const [Color(0xFF1B3A2F), Color(0xFF3E5C50)]; // mountains
    case 'salavat':
      return const [Color(0xFF0B3D2E), Color(0xFF145C45)]; // mosque green
    case 'lailaheillallah':
      return const [Color(0xFF012A36), Color(0xFF01586E)]; // deep sea
    default:
      return const [Color(0xFF1B6B4F), Color(0xFF14532D)];
  }
}

/// Counter screen: tap, choose a target, simple completion feedback.
class CounterScreen extends ConsumerStatefulWidget {
  final Dhikr dhikr;
  const CounterScreen({super.key, required this.dhikr});

  @override
  ConsumerState<CounterScreen> createState() => _CounterScreenState();
}

class _CounterScreenState extends ConsumerState<CounterScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bumpController;
  late final FlutterTts _arabicTts;
  bool _speakingArabic = false;

  @override
  void initState() {
    super.initState();
    _bumpController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
      lowerBound: 0.9,
      upperBound: 1.0,
      value: 1.0,
    );
    _arabicTts = FlutterTts();
    _arabicTts.setLanguage('ar-SA');
    _arabicTts.setSpeechRate(0.38);
    _arabicTts.setCompletionHandler(() {
      if (mounted) setState(() => _speakingArabic = false);
    });
  }

  @override
  void dispose() {
    _bumpController.dispose();
    _arabicTts.stop();
    super.dispose();
  }

  Future<void> _speakArabic(String arabic) async {
    if (_speakingArabic) {
      await _arabicTts.stop();
      setState(() => _speakingArabic = false);
      return;
    }
    await _arabicTts.stop();
    setState(() => _speakingArabic = true);
    await _arabicTts.speak(arabic);
  }

  Future<void> _onTap(CounterNotifier notifier, CounterState state) async {
    if (state.isComplete) return;
    HapticFeedback.lightImpact();
    _bumpController.reverse().then((_) => _bumpController.forward());
    await notifier.tap();
    final newBadges = await checkAndAwardBadges(ref);
    if (newBadges.isNotEmpty && mounted) {
      for (final badge in newBadges) {
        _showBadgeEarnedSnack(badge);
      }
    }
  }

  void _showBadgeEarnedSnack(AppBadge badge) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
        content: Row(
          children: [
            Text(badge.emoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 12),
            Expanded(
              child: Text('New badge: ${badge.title}! ${badge.description}'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showEditCountDialog(
    BuildContext context,
    CounterNotifier notifier,
    CounterState state,
  ) async {
    final controller = TextEditingController(text: '${state.count}');
    final newValue = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit count'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Current count',
            helperText: 'Fix it if you tapped too many (or too few) times.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final parsed = int.tryParse(controller.text.trim());
              Navigator.of(ctx).pop(parsed);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (newValue != null) {
      await notifier.setCount(newValue);
    }
  }

  void _showCompletionSheet(BuildContext context, CounterState state) {
    HapticFeedback.heavyImpact();
    showModalBottomSheet(
      context: context,
      isDismissible: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.auto_awesome, size: 56, color: Colors.amber),
            const SizedBox(height: 12),
            Text(
              'Completed! 🎉',
              style: Theme.of(ctx).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              '${state.dhikr.transliteration} — recited ${state.target} times.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Continue'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dhikr = widget.dhikr;
    final state = ref.watch(counterProvider(dhikr));
    final notifier = ref.read(counterProvider(dhikr).notifier);

    ref.listen(counterProvider(dhikr), (prev, next) {
      if (next.justCompleted) {
        _showCompletionSheet(context, next);
        notifier.acknowledgeCompletion();
      }
    });

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          dhikr.transliteration,
          style: const TextStyle(color: Colors.white),
        ),
        actions: [
          IconButton(
            tooltip: 'Edit count',
            onPressed: () => _showEditCountDialog(context, notifier, state),
            icon: const Icon(Icons.edit_outlined, color: Colors.white),
          ),
          PopupMenuButton<int>(
            tooltip: 'Choose target',
            onSelected: notifier.changeTarget,
            itemBuilder: (_) => dhikr.targetPresets
                .map((t) => PopupMenuItem(value: t, child: Text('$t reps')))
                .toList(),
            icon: const Icon(Icons.flag_outlined, color: Colors.white),
          ),
        ],
      ),
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: _backgroundGradientFor(dhikr.id),
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 56),
              Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      dhikr.arabic,
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            color: Colors.white,
                            shadows: const [
                              Shadow(blurRadius: 12, color: Colors.black54),
                            ],
                          ),
                      textDirection: TextDirection.rtl,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Material(
                    color: _speakingArabic
                        ? Colors.white.withAlpha(60)
                        : Colors.transparent,
                    shape: const CircleBorder(),
                    child: IconButton(
                      tooltip: 'Listen in Arabic',
                      onPressed: () => _speakArabic(dhikr.arabic),
                      icon: Icon(
                        _speakingArabic ? Icons.volume_up : Icons.volume_up_outlined,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  dhikr.meaning,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withAlpha(230),
                        shadows: const [
                          Shadow(blurRadius: 8, color: Colors.black45),
                        ],
                      ),
                  textAlign: TextAlign.center,
                ),
              ),
              if (dhikr.description != null) ...[
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Text(
                    dhikr.description!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.white.withAlpha(190),
                          shadows: const [
                            Shadow(blurRadius: 6, color: Colors.black45),
                          ],
                        ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
              if (dhikr.intention != null) ...[
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Text(
                    'Intention: ${dhikr.intention!}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.white.withAlpha(190),
                          fontStyle: FontStyle.italic,
                          shadows: const [
                            Shadow(blurRadius: 6, color: Colors.black45),
                          ],
                        ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
              const Spacer(),
              Expanded(
                flex: 6,
                child: Center(
                  child: GestureDetector(
                    onTap: () => _onTap(notifier, state),
                    child: ScaleTransition(
                      scale: _bumpController,
                      child: ProgressRing(
                        progress: state.progress,
                        count: state.count,
                        target: state.target,
                        trackColorOverride: Colors.white.withAlpha(60),
                        progressColorOverride: Colors.white,
                        textColorOverride: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 32, top: 8),
                child: Text(
                  state.isComplete
                      ? "You've reached your goal"
                      : 'Tap to continue',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withAlpha(220),
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
