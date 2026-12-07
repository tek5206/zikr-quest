import 'package:flutter/material.dart';

/// Sevimli, basit vektör çizimli bir "gezgin" karakter.
///
/// Dışarıdan video/resim dosyası gerektirmez — tamamen kod ile çizilir,
/// bu yüzden her zikirde tutarlı kalır ve asset indirmeye gerek kalmaz.
///
/// [stretch] 0 (yerde, sıkışık) ile 1 (havada, uzamış) arası; zıplama
/// animasyonunun neresinde olduğumuzu belirler ve squash&stretch efekti
/// üretir. [facingRight] karakterin hangi yöne baktığını belirler.
class QuestCharacter extends StatelessWidget {
  final double stretch;
  final bool facingRight;
  final Color bodyColor;
  final Color accentColor;

  const QuestCharacter({
    super.key,
    required this.stretch,
    this.facingRight = true,
    this.bodyColor = const Color(0xFFFFB84D),
    this.accentColor = const Color(0xFF2E7D4F),
  });

  @override
  Widget build(BuildContext context) {
    // Havadayken hafifçe uzasın (scaleY artar, scaleX azalır);
    // yerdeyken hafifçe sıkışsın (squash).
    final scaleY = 1.0 + 0.22 * stretch;
    final scaleX = 1.0 - 0.14 * stretch;
    final legSpread = 6 * (1 - stretch); // havadayken bacaklar toplanır

    return Transform(
      alignment: Alignment.bottomCenter,
      transform: Matrix4.identity()
        ..scale(facingRight ? scaleX : -scaleX, scaleY),
      child: SizedBox(
        width: 46,
        height: 54,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.bottomCenter,
          children: [
            // Gölge yerine küçük bir sırt çantası.
            Positioned(
              right: 2,
              top: 14,
              child: Container(
                width: 14,
                height: 18,
                decoration: BoxDecoration(
                  color: accentColor,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
            // Bacaklar.
            Positioned(
              bottom: 0,
              left: 10 - legSpread,
              child: _Leg(),
            ),
            Positioned(
              bottom: 0,
              right: 10 - legSpread,
              child: _Leg(),
            ),
            // Gövde.
            Positioned(
              bottom: 10,
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: bodyColor,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                        color: Colors.black26,
                        blurRadius: 4,
                        offset: Offset(0, 2)),
                  ],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Gözler.
                    Positioned(
                      top: 11,
                      left: 8,
                      child: _Eye(),
                    ),
                    Positioned(
                      top: 11,
                      right: 8,
                      child: _Eye(),
                    ),
                    // Gülümseme.
                    Positioned(
                      bottom: 8,
                      child: Container(
                        width: 12,
                        height: 5,
                        decoration: const BoxDecoration(
                          color: Colors.black87,
                          borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(8),
                            bottomRight: Radius.circular(8),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Eye extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 5,
      height: 5,
      decoration: const BoxDecoration(
        color: Colors.black87,
        shape: BoxShape.circle,
      ),
    );
  }
}

class _Leg extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 9,
      height: 12,
      decoration: BoxDecoration(
        color: Colors.black87.withAlpha(140),
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}
