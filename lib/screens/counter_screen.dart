import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_badge.dart';
import '../models/dhikr.dart';
import '../state/profile_providers.dart';
import '../state/providers.dart';
import '../widgets/progress_ring.dart';
import '../widgets/video_background.dart';

/// Her zikir videosu henüz eklenmemişken (veya oynatma başarısız olursa)
/// gösterilecek, zikrin temasına uygun gradient renkler.
List<Color> _fallbackGradientFor(String dhikrId) {
  switch (dhikrId) {
    case 'estagfirullah':
      return const [Color(0xFF0D1B2A), Color(0xFF1B263B)]; // gece
    case 'subhanallah':
      return const [Color(0xFF2C5F8A), Color(0xFF8ECAE6)]; // gökyüzü
    case 'elhamdulillah':
      return const [Color(0xFFB85C00), Color(0xFFFFB703)]; // gündoğumu
    case 'allahuekber':
      return const [Color(0xFF1B3A2F), Color(0xFF3E5C50)]; // dağlar
    case 'salavat':
      return const [Color(0xFF0B3D2E), Color(0xFF145C45)]; // cami yeşili
    case 'lailaheillallah':
      return const [Color(0xFF012A36), Color(0xFF01586E)]; // derin deniz
    default:
      return const [Color(0xFF1B6B4F), Color(0xFF14532D)];
  }
}

/// Sayaç ekranı: v1 — dokunma, hedef seçimi, basit tamamlanma geri bildirimi.
///
/// NOT: Gerçek Lottie animasyonu / özel sesler Faz (Task) 6'da eklenecek.
/// Şimdilik Flutter'ın yerleşik HapticFeedback + basit bir ölçek animasyonu
/// kullanılıyor, böylece ekran ek asset dosyası olmadan da çalışır.
class CounterScreen extends ConsumerStatefulWidget {
  final Dhikr dhikr;
  const CounterScreen({super.key, required this.dhikr});

  @override
  ConsumerState<CounterScreen> createState() => _CounterScreenState();
}

class _CounterScreenState extends ConsumerState<CounterScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bumpController;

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
              child: Text('Yeni rozet: ${badge.title}! ${badge.description}'),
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
              'Tamamlandı! 🎉',
              style: Theme.of(ctx).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              '${state.dhikr.transliteration} — ${state.target} kere çekildi.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Devam et'),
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
            tooltip: 'Hedef seç',
            onSelected: notifier.changeTarget,
            itemBuilder: (_) => dhikr.targetPresets
                .map((t) => PopupMenuItem(value: t, child: Text('$t tekrar')))
                .toList(),
            icon: const Icon(Icons.flag_outlined, color: Colors.white),
          ),
        ],
      ),
      body: VideoBackground(
        assetPath: dhikr.videoAsset,
        fallbackGradient: _fallbackGradientFor(dhikr.id),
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
                  dhikr.meaningTr,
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
                      ? 'Hedefe ulaştın'
                      : 'Devam etmek için dokun',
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
