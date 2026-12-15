import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/painting.dart' show applyBoxFit;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/bead_skin.dart';
import '../state/bead_skin_provider.dart';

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

  /// Boncuk sayısı her zaman sabit — klasik 33'lük tesbih. Hedef (10, 33,
  /// 99, 100, 1000 ...) bunu hiç etkilemez; gerçek hedef ilerlemesi ayrı
  /// bir yayla ([_TasbihPainter] içindeki altın ark) gösterilir.
  static const _beadCount = 33;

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
      height: size + size * 0.16, // altta sarkan püskül için ekstra boşluk
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          SizedBox(
            width: size,
            height: size + size * 0.16,
            child: AnimatedBuilder(
              animation: _swingAnimation,
              builder: (context, _) => CustomPaint(
                painter: _TasbihPainter(
                  count: widget.count,
                  target: widget.target,
                  beadCount: ProgressRing._beadCount,
                  frameColor: widget.trackColorOverride ?? scheme.surfaceContainerHighest,
                  beadColor: _ProgressRingPalette.beadBase,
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

  /// Yanmamış (henüz sayılmamış) boncukların sabit rengi — koyu, camsı bir
  /// zümrüt yeşili; lacivert arka plan ve altın "yanmış" boncuklarla iyi
  /// kontrast oluşturuyor. Kasıtlı olarak [trackColorOverride]'a bağlı
  /// değil: o parametre sadece ince çerçeve çizgileri için kullanılıyor.
  static const beadBase = Color(0xFF2E6F63);
}

class _TasbihPainter extends CustomPainter {
  final int count;
  final int target;
  final int beadCount;
  final Color frameColor;
  final Color beadColor;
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
    required this.beadCount,
    required this.frameColor,
    required this.beadColor,
    required this.litColor,
    this.tasselSwingAngle = 0,
    this.beadImage,
  });

  static Color _mix(Color a, Color b, double t) => Color.lerp(a, b, t)!;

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

  void _paintBead(Canvas canvas, Offset center, double radius, Color base) {
    final light = _mix(base, Colors.white, 0.45);
    final dark = _mix(base, Colors.black, 0.35);
    final rect = Rect.fromCircle(center: center, radius: radius);
    final fill = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.35, -0.4),
        radius: 1.05,
        colors: [light, base, dark],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(rect);
    canvas.drawCircle(center, radius, fill);

    // Küçük parlama noktası — camsı/taş boncuk hissi.
    final highlight = Paint()
      ..color = Colors.white.withAlpha(140)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      center + Offset(-radius * 0.32, -radius * 0.34),
      radius * 0.22,
      highlight,
    );

    // Belirgin dış kenar — boncukların birbirinden ve arka plandan net
    // ayrışması için; gradyanın koyu ucundan biraz daha koyu, ince bir
    // çizgi (her iki temada da görünür kalsın diye siyaha değil, boncuğun
    // kendi rengine göre karartılmış bir tona dayanıyor).
    final edge = _mix(base, Colors.black, 0.55);
    canvas.drawCircle(
      center,
      radius - max(0.5, radius * 0.045),
      Paint()
        ..color = edge
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(1.0, radius * 0.09),
    );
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

  void _paintTassel(Canvas canvas, Offset beadCenter, double beadRadius, Color base) {
    final dark = _mix(base, Colors.black, 0.25);
    final darker = _mix(base, Colors.black, 0.45);

    // Boncuğu püskülün gövdesine bağlayan dar "boyun".
    final neckTop = beadCenter.dy + beadRadius * 0.55;
    final neckBottom = beadCenter.dy + beadRadius * 1.6;
    final neckRect = RRect.fromRectAndRadius(
      Rect.fromLTRB(
        beadCenter.dx - beadRadius * 0.32,
        neckTop,
        beadCenter.dx + beadRadius * 0.32,
        neckBottom,
      ),
      Radius.circular(beadRadius * 0.2),
    );
    canvas.drawRRect(neckRect, Paint()..color = dark);

    // Aşağı doğru genişleyen püskül gövdesi.
    final bodyTop = neckBottom;
    final bodyBottom = beadCenter.dy + beadRadius * 3.6;
    final topHalfWidth = beadRadius * 0.4;
    final bottomHalfWidth = beadRadius * 1.15;

    final body = Path()
      ..moveTo(beadCenter.dx - topHalfWidth, bodyTop)
      ..lineTo(beadCenter.dx + topHalfWidth, bodyTop)
      ..lineTo(beadCenter.dx + bottomHalfWidth, bodyBottom - beadRadius * 0.3)
      ..quadraticBezierTo(
        beadCenter.dx, bodyBottom + beadRadius * 0.2,
        beadCenter.dx - bottomHalfWidth, bodyBottom - beadRadius * 0.3,
      )
      ..close();
    canvas.drawPath(body, Paint()..color = dark);

    // İplik çizgileri — dokuyu veren ince ayraç çizgiler.
    final strandPaint = Paint()
      ..color = darker
      ..strokeWidth = max(0.6, beadRadius * 0.05)
      ..style = PaintingStyle.stroke;
    const strands = 5;
    for (var i = 0; i <= strands; i++) {
      final f = i / strands;
      final xTop = beadCenter.dx - topHalfWidth + f * (topHalfWidth * 2);
      final xBottom = beadCenter.dx - bottomHalfWidth + f * (bottomHalfWidth * 2);
      canvas.drawLine(
        Offset(xTop, bodyTop + 1),
        Offset(xBottom, bodyBottom - beadRadius * 0.35),
        strandPaint,
      );
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final ringSize = size.width; // kare alan; alttaki ekstra pay sadece püskül için
    final center = Offset(ringSize / 2, ringSize / 2);
    final outerRadius = ringSize / 2 - 2;

    // Dış ince çerçeve.
    canvas.drawCircle(
      center,
      outerRadius,
      Paint()
        ..color = frameColor.withAlpha(46)
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(1.0, ringSize * 0.004),
    );

    final beadRadius = ringSize * 0.044;
    final ringRadius = outerRadius - beadRadius - ringSize * 0.012;
    final innerFrameRadius = ringRadius - beadRadius - ringSize * 0.018;

    // İç ince çerçeve (boncukların hemen içinde) — sadece boncuklara eşlik
    // eden soluk bir iz, ilerleme yayıyla ilgisi yok.
    canvas.drawCircle(
      center,
      innerFrameRadius,
      Paint()
        ..color = frameColor.withAlpha(46)
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(1.0, ringSize * 0.003),
    );

    // Gerçek hedef ilerlemesi (count/target) — boncuklardan tamamen
    // bağımsız, merkeze daha yakın (boncukların hemen dibinde değil),
    // saat 12'den başlayıp saat yönünde dolan bir yay. Hedef 10 ise 10'da,
    // 100 ise 100'de tam bir çember olur. Rengi ilerledikçe kırmızıdan
    // yeşile geçer.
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
      final arcRect = Rect.fromCircle(center: center, radius: arcRadius);
      canvas.drawArc(
        arcRect,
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

    final topIndex = 0;
    final bottomIndex = (beadCount / 2).round() % beadCount;
    // Boncuklar HER ZAMAN sabit 33'lük bir halka — hedeften tamamen
    // bağımsız. Dokunuş sayısına göre tek tek yanar, 33'te bir tur
    // tamamlayıp (mod) baştan başlar; gerçek tamamlanma yukarıdaki altın
    // yayla gösterilir, bu yüzden boncuklar hiçbir zaman "zorla" tam dolu
    // gösterilmez.
    final litCount = count % beadCount;

    // Önce alttaki ayraç boncuğun püskülünü (boncuktan önce, en altta kalsın
    // diye) hesaplamak için pozisyonunu bulup en sona çiziyoruz.
    Offset? tasselAnchor;
    double tasselBeadRadius = beadRadius;

    for (var i = 0; i < beadCount; i++) {
      final angle = -pi / 2 + i * (2 * pi / beadCount);
      final beadCenter = center + Offset(cos(angle), sin(angle)) * ringRadius;
      final isMarker = i == topIndex || i == bottomIndex;
      // Marker boncuklar sadece boyutça büyük — rengi diğer boncuklar gibi
      // gerçek ilerlemeye göre belirleniyor, yoksa "zaten altın" oldukları
      // için ilk dokunuşlar görünmez, ilerleme atlıyormuş gibi hissettirir.
      final isLit = i < litCount;
      final r = isMarker ? beadRadius * 1.32 : beadRadius;
      final color = isLit ? litColor : beadColor;

      final image = beadImage;
      if (image != null) {
        _paintBeadImage(canvas, beadCenter, r, image, isLit: isLit);
      } else {
        _paintBead(canvas, beadCenter, r, color);
      }

      if (i == bottomIndex) {
        tasselAnchor = beadCenter;
        tasselBeadRadius = r;
      }
    }

    if (tasselAnchor != null) {
      // Püskülü, bağlandığı boncuğun merkezi etrafında kısa bir sarkaç gibi
      // sallıyoruz — gerçek bir tesbihte her dokunuşta ayraç boncuğun
      // oynaması gibi.
      canvas.save();
      canvas.translate(tasselAnchor.dx, tasselAnchor.dy);
      canvas.rotate(tasselSwingAngle);
      canvas.translate(-tasselAnchor.dx, -tasselAnchor.dy);
      _paintTassel(canvas, tasselAnchor, tasselBeadRadius, beadColor);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _TasbihPainter oldDelegate) =>
      oldDelegate.count != count ||
      oldDelegate.target != target ||
      oldDelegate.beadCount != beadCount ||
      oldDelegate.frameColor != frameColor ||
      oldDelegate.beadColor != beadColor ||
      oldDelegate.litColor != litColor ||
      oldDelegate.tasselSwingAngle != tasselSwingAngle ||
      oldDelegate.beadImage != beadImage;
}
