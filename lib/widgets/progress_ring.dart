import 'dart:math';
import 'package:flutter/material.dart';

/// Tesbih (prayer-beads) temalı ilerleme göstergesi.
///
/// Klasik bir 33'lük tesbih gibi çizilir: dış ince çerçeve, bir halka dolusu
/// cam/taş görünümlü boncuk, üstte "imam" boncuğu, altta püsküllü ayraç
/// boncuğu ve ortada büyük sayaç. İlerledikçe boncuklar sırayla (üstten
/// saat yönünde) sönükten altın renge döner — gerçek bir tesbihte parmakla
/// kaydırılan boncuklar gibi.
class ProgressRing extends StatelessWidget {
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

  /// Hedef gerçek bir tesbihin boncuk sayısına yakınsa (3-99 arası) halka
  /// tam olarak o kadar boncuktan oluşur — her dokunuşta tek boncuk yanar.
  /// Çok büyük hedeflerde (ör. 300, 1000) 33 boncukluk klasik bir halka
  /// kullanılır ve halka her turda (33 dokunuşta) sıfırlanıp yeniden
  /// başlar — fiziksel bir tesbihi birden fazla kez çevirmek gibi. Hangi
  /// durumda olursa olsun, boncuk ilerlemesi her zaman DOKUNUŞ SAYISINA
  /// bağlıdır, hedefe oranına değil — böylece hiçbir dokunuş atlanmaz ya
  /// da birikip birden fazla boncuğu birden yakmaz.
  int get _beadCount => (target >= 3 && target <= 99) ? target : 33;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textColor = textColorOverride;
    return SizedBox(
      width: size,
      height: size + size * 0.16, // altta sarkan püskül için ekstra boşluk
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          SizedBox(
            width: size,
            height: size + size * 0.16,
            child: CustomPaint(
              painter: _TasbihPainter(
                count: count,
                target: target,
                beadCount: _beadCount,
                frameColor: trackColorOverride ?? scheme.surfaceContainerHighest,
                beadColor: _ProgressRingPalette.beadBase,
                litColor: progressColorOverride ?? scheme.primary,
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
                    '$count',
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
                    '$target',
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

  _TasbihPainter({
    required this.count,
    required this.target,
    required this.beadCount,
    required this.frameColor,
    required this.beadColor,
    required this.litColor,
  });

  static Color _mix(Color a, Color b, double t) => Color.lerp(a, b, t)!;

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

    // İç ince çerçeve, boncukların hemen içinde.
    canvas.drawCircle(
      center,
      ringRadius - beadRadius - ringSize * 0.018,
      Paint()
        ..color = frameColor.withAlpha(46)
        ..style = PaintingStyle.stroke
        ..strokeWidth = max(1.0, ringSize * 0.003),
    );

    final topIndex = 0;
    final bottomIndex = (beadCount / 2).round() % beadCount;
    // Boncuk ilerlemesi doğrudan dokunuş sayısına bağlı (hedefe ORANINA
    // değil): her dokunuş tam olarak bir boncuk yakar. Hedefe ulaşılınca
    // halka tamamen dolu gösterilir; aksi halde beadCount'u aşan dokunuşlar
    // halkayı turlayarak (mod) sıfırdan doldurur.
    final reachedTarget = target > 0 && count >= target;
    final litCount = beadCount == 0
        ? 0
        : reachedTarget
            ? beadCount
            : count % beadCount;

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

      _paintBead(canvas, beadCenter, r, color);

      if (i == bottomIndex) {
        tasselAnchor = beadCenter;
        tasselBeadRadius = r;
      }
    }

    if (tasselAnchor != null) {
      _paintTassel(canvas, tasselAnchor, tasselBeadRadius, beadColor);
    }
  }

  @override
  bool shouldRepaint(covariant _TasbihPainter oldDelegate) =>
      oldDelegate.count != count ||
      oldDelegate.target != target ||
      oldDelegate.beadCount != beadCount ||
      oldDelegate.frameColor != frameColor ||
      oldDelegate.beadColor != beadColor ||
      oldDelegate.litColor != litColor;
}
