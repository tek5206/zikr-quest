import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/painting.dart' show applyBoxFit;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/bead_skin.dart';
import '../state/bead_skin_provider.dart';
import 'bead_painting.dart';

/// Decodes and caches the [BeadSkin] images used to "skin" the tasbih
/// beads, so switching screens or rebuilding never re-decodes the same
/// asset twice. Keyed by asset path; shared process-wide.
class _BeadSkinImageCache {
  static final Map<String, Future<ui.Image>> _cache = {};

  static Future<ui.Image> load(String assetPath) {
    return _cache.putIfAbsent(assetPath, () async {
      final data = await rootBundle.load(assetPath);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final frame = await codec.getNextFrame();
      return frame.image;
    });
  }
}

/// Tesbih (prayer-beads) temalı ilerleme göstergesi.
///
/// Klasik bir 33'lük tesbih gibi çizilir: dış ince çerçeve, HER ZAMAN sabit
/// 33 boncuktan oluşan bir halka (hedef ne olursa olsun — 10, 33, 100, 1000
/// fark etmez), üstte "imam" boncuğu, altta püsküllü ayraç boncuğu ve
/// ortada büyük sayaç. Boncuklar dokunuş sayısına göre tek tek yanar, 33'te
/// bir tur tamamlayıp baştan başlar (gerçek bir tesbihi birden fazla kez
/// çevirmek gibi). Boncukların içinde, gerçek hedefe (count/target) göre
/// dolan ayrı bir altın ilerleme yayı bulunur — 10 hedefte 10'da, 100
/// hedefte 100'de tam dolar.
class ProgressRing extends ConsumerStatefulWidget {
  final double progress; // 0..1
  final int count;
  final int target;
  final double size;

  /// Video arka plan üzerinde kullanılırken tema renkleri yerine
  /// (beyaz/camsı) özel renkler vermek için — null bırakılırsa tema rengi
  /// kullanılır.
  final Color? trackColorOverride;
  final Color? progressColorOverride;
  final Color? textColorOverride;

  const ProgressRing({
    super.key,
    required this.progress,
    required this.count,
    required this.target,
    this.size = 260,
    this.trackColorOverride,
    this.progressColorOverride,
    this.textColorOverride,
  });

  @override
  ConsumerState<ProgressRing> createState() => _ProgressRingState();
}

class _ProgressRingState extends ConsumerState<ProgressRing> with SingleTickerProviderStateMixin {
  late final AnimationController _swingController;
  late final Animation<double> _swingAnimation;

  // The currently selected bead skin's decoded image, once loaded — null
  // while loading (falls back to the classic colored beads meanwhile) or
  // when [BeadSkin.classic] is selected. [_loadedSkin] guards against a
  // slow-finishing load for a skin the user has since switched away from
  // overwriting a newer one.
  ui.Image? _beadImage;
  BeadSkin? _loadedSkin;

  void _loadBeadImage(BeadSkin skin) {
    _loadedSkin = skin;
    final asset = skin.assetPath;
    if (asset == null) {
      _beadImage = null;
      return;
    }
    _BeadSkinImageCache.load(asset).then((img) {
      if (mounted && _loadedSkin == skin) {
        setState(() => _beadImage = img);
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _swingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 550),
    );
    // Gerçek bir tesbih püskülü gibi: ilk tık sertçe bir yöne sallar, sonra
    // sönümlenerek birkaç kez geri sallanıp durur.
    _swingAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 0.34), weight: 18),
      TweenSequenceItem(tween: Tween(begin: 0.34, end: -0.20), weight: 22),
      TweenSequenceItem(tween: Tween(begin: -0.20, end: 0.10), weight: 22),
      TweenSequenceItem(tween: Tween(begin: 0.10, end: -0.04), weight: 20),
      TweenSequenceItem(tween: Tween(begin: -0.04, end: 0.0), weight: 18),
    ]).animate(CurvedAnimation(parent: _swingController, curve: Curves.easeOut));
    _loadBeadImage(ref.read(beadSkinProvider));
  }

  @override
  void didUpdateWidget(covariant ProgressRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Her dokunuşta (sayaç değiştiğinde) püskülü yeniden salla.
    if (widget.count != oldWidget.count) {
      _swingController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _swingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textColor = widget.textColorOverride;
    final size = widget.size;
    final beadSkin = ref.watch(beadSkinProvider);
    // The skin changed since the image we have (or lack) was loaded for —
    // kick off loading the new one (or clear back to the classic colored
    // beads). The AnimatedBuilder below still repaints every animation
    // tick using whatever `_beadImage` currently holds; this only updates
    // which image that is, via the later `setState` in [_loadBeadImage].
    if (_loadedSkin != beadSkin) {
      _loadBeadImage(beadSkin);
    }
    return SizedBox(
      width: size,
      height: size * tasbihHeightFactor, // altta sarkan püskül için ekstra boşluk
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          SizedBox(
            width: size,
            height: size * tasbihHeightFactor,
            child: AnimatedBuilder(
              animation: _swingAnimation,
              builder: (context, _) => CustomPaint(
                painter: _TasbihPainter(
                  count: widget.count,
                  target: widget.target,
                  frameColor: widget.trackColorOverride ?? scheme.surfaceContainerHighest,
                  litColor: widget.progressColorOverride ?? scheme.primary,
                  tasselSwingAngle: _swingAnimation.value,
                  beadImage: _beadImage,
                ),
              ),
            ),
          ),
          SizedBox(
            width: size,
            height: size,
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    '${widget.count}',
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: textColor ?? _ProgressRingPalette.mint,
                          height: 1,
                        ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '/',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: textColor != null
                              ? textColor.withAlpha(191)
                              : scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '${widget.target}',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: textColor != null
                              ? textColor.withAlpha(191)
                              : scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bu dosyaya özel, tema dosyasına dokunmadan kullanılan vurgu rengi —
/// sayacın merkezindeki canlı rakam için.
class _ProgressRingPalette {
  static const mint = Color(0xFF5EEAD4);
}

class _TasbihPainter extends CustomPainter {
  final int count;
  final int target;
  final Color frameColor;
  final Color litColor;

  /// Alttaki ayraç/püskül boncuğunun o anki sallanma açısı (radyan) —
  /// her dokunuşta [_ProgressRingState] tarafından kısa, sönümlenen bir
  /// salınımla 0'dan başlatılıp 0'a döndürülür.
  final double tasselSwingAngle;

  /// Seçili boncuk deseni (bir bayrak veya cami fotoğrafı) varsa onun
  /// çözülmüş görseli — null ise klasik renkli/camsı boncuklar çizilir.
  final ui.Image? beadImage;

  _TasbihPainter({
    required this.count,
    required this.target,
    required this.frameColor,
    required this.litColor,
    this.tasselSwingAngle = 0,
    this.beadImage,
  });

  /// Hedefe ilerleme yayının rengi: başlangıçta kırmızı, ortada altın/amber,
  /// tamamlanmaya yaklaştıkça yeşile döner.
  static Color _progressArcColor(double t) {
    const red = Color(0xFFE5484D);
    const amber = Color(0xFFF2B705);
    const green = Color(0xFF30A46C);
    if (t <= 0.5) {
      return Color.lerp(red, amber, t / 0.5)!;
    }
    return Color.lerp(amber, green, (t - 0.5) / 0.5)!;
  }

  /// Seçili bayrak/cami deseniyle bir boncuk çizer: görsel daireye kırpılıp
  /// "cover" ile sığdırılır; henüz "yanmamış" (sayılmamış) boncuklar
  /// yarı saydam koyu bir örtüyle soldurulur ki ilerleme hâlâ okunur
  /// kalsın, "yanmış" olanlar tam parlaklıkta ve ince altın bir halkayla
  /// vurgulanır. Kenar çizgisi, klasik boncuklarla tutarlı kalsın diye
  /// aynı şekilde çiziliyor.
  void _paintBeadImage(
    Canvas canvas,
    Offset center,
    double radius,
    ui.Image image, {
    required bool isLit,
  }) {
    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.save();
    canvas.clipPath(Path()..addOval(rect));
    final srcSize = Size(image.width.toDouble(), image.height.toDouble());
    final fitted = applyBoxFit(BoxFit.cover, srcSize, rect.size);
    final srcRect = Alignment.center.inscribe(fitted.source, Offset.zero & srcSize);
    canvas.drawImageRect(image, srcRect, rect, Paint());
    if (!isLit) {
      canvas.drawRect(rect, Paint()..color = Colors.black.withAlpha(140));
    }
    canvas.restore();

    if (isLit) {
      canvas.drawCircle(
        center,
        radius - max(0.5, radius * 0.06),
        Paint()
          ..color = litColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = max(1.2, radius * 0.11),
      );
    } else {
      canvas.drawCircle(
        center,
        radius - max(0.5, radius * 0.045),
        Paint()
          ..color = Colors.black.withAlpha(140)
          ..style = PaintingStyle.stroke
          ..strokeWidth = max(1.0, radius * 0.09),
      );
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    // Boncuklar HER ZAMAN sabit 33'lük bir halka — hedeften tamamen
    // bağımsız. Dokunuş sayısına göre tek tek yanar, 33'te bir tur
    // tamamlayıp (mod) baştan başlar; gerçek tamamlanma aşağıdaki yayla
    // gösterilir, bu yüzden boncuklar hiçbir zaman "zorla" tam dolu
    // gösterilmez. Marker boncuklar sadece boyutça büyük, rengi diğerleri
    // gibi ilerlemeye göre belirleniyor.
    final litCount = count % tasbihBeadCount;
    final innerFrameRadius = paintTasbih(
      canvas,
      size.width,
      frameColor: frameColor,
      tasselSwingAngle: tasselSwingAngle,
      paintBead: (i, beadCenter, r) {
        final isLit = i < litCount;
        final image = beadImage;
        if (image != null) {
          _paintBeadImage(canvas, beadCenter, r, image, isLit: isLit);
        } else {
          paintGlassBead(canvas, beadCenter, r, isLit ? litColor : beadBaseColor);
        }
      },
    );

    // Gerçek hedef ilerlemesi (count/target) — boncuklardan tamamen
    // bağımsız, merkeze daha yakın (boncukların hemen dibinde değil),
    // saat 12'den başlayıp saat yönünde dolan bir yay. Hedef 10 ise 10'da,
    // 100 ise 100'de tam bir çember olur. Rengi ilerledikçe kırmızıdan
    // yeşile geçer.
    final ringSize = size.width;
    final center = Offset(ringSize / 2, ringSize / 2);
    final realProgress = target > 0 ? (count / target).clamp(0.0, 1.0) : 0.0;
    final arcRadius = innerFrameRadius * 0.8;
    canvas.drawCircle(
      center,
      arcRadius,
      Paint()
        ..color = frameColor.withAlpha(30)
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(1.0, ringSize * 0.003),
    );
    if (realProgress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: arcRadius),
        -pi / 2,
        2 * pi * realProgress,
        false,
        Paint()
          ..color = _progressArcColor(realProgress)
          ..style = PaintingStyle.stroke
          ..strokeWidth = max(2.0, ringSize * 0.014)
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TasbihPainter oldDelegate) =>
      oldDelegate.count != count ||
      oldDelegate.target != target ||
      oldDelegate.frameColor != frameColor ||
      oldDelegate.litColor != litColor ||
      oldDelegate.tasselSwingAngle != tasselSwingAngle ||
      oldDelegate.beadImage != beadImage;
}
