import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_badge.dart';
import '../models/dhikr.dart';
import '../models/quest_theme.dart';
import '../state/profile_providers.dart';
import '../state/providers.dart';
import '../widgets/progress_ring.dart';
import '../widgets/quest/quest_scene.dart';

/// Sayaç ekranı: dokunuşla ilerleyen "quest" sahnesi (zıplayan karakter),
/// hedef seçimi, basit tamamlanma geri bildirimi.
class CounterScreen extends ConsumerStatefulWidget {
  final Dhikr dhikr;
  const CounterScreen({super.key, required this.dhikr});

  @override
  ConsumerState<CounterScreen> createState() => _CounterScreenState();
}

class _CounterScreenState extends ConsumerState<CounterScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bumpController;
  int _jumpTrigger = 0;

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
  }

  @override
  void dispose() {
    _bumpController.dispose();
    super.dispose();
  }

  Future<void> _onTap(CounterNotifier notifier, CounterState state) async {
    if (state.isComplete) return;
    HapticFeedback.lightImpact();
    _bumpController.reverse().then((_) => _bumpController.forward());
    setState(() => _jumpTrigger++);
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
      body: QuestScene(
        questType: questTypeFor(dhikr.id),
        progress: state.progress,
        jumpTrigger: _jumpTrigger,
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 56),
              Text(
                dhikr.arabic,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      shadows: const [
                        Shadow(blurRadius: 12, color: Colors.black54),
                      ],
                    ),
                textDirection: TextDirection.rtl,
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
