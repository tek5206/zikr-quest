import 'package:flutter/material.dart';

import '../../models/quest_theme.dart';

/// Tek bir basamak/platform görseli (tahta, kaya, zambak yaprağı, bulut...).
///
/// [justLanded] kısa süreliğine true olur (iniş efekti: sallanma, dalga,
/// çatlama vb.). [broken] true ise (sadece crumblingRocks / towerEscape)
/// platform düşüyor/yanıyor demektir ve kayboluyor.
class QuestPlatform extends StatelessWidget {
  final QuestType type;
  final bool justLanded;
  final bool broken;
  final double size;

  const QuestPlatform({
    super.key,
    required this.type,
    required this.size,
    this.justLanded = false,
    this.broken = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = questThemes[type]!;

    final child = switch (type) {
      QuestType.bridge => _plank(theme),
      QuestType.stones => _stone(theme),
      QuestType.crumblingRocks => _crumblingRock(theme),
      QuestType.lilyPads => _lilyPad(theme),
      QuestType.towerEscape => _plank(theme, narrow: true),
      QuestType.clouds => _cloud(theme),
    };

    return AnimatedScale(
      scale: broken ? 0.0 : 1.0,
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeIn,
      child: AnimatedOpacity(
        opacity: broken ? 0.0 : 1.0,
        duration: const Duration(milliseconds: 420),
        child: AnimatedRotation(
          turns: justLanded && type == QuestType.bridge ? 0.02 : 0.0,
          duration: const Duration(milliseconds: 180),
          child: AnimatedScale(
            scale: justLanded ? 1.12 : 1.0,
            duration: const Duration(milliseconds: 160),
            curve: Curves.easeOut,
            child: SizedBox(width: size, height: size * 0.5, child: child),
          ),
        ),
      ),
    );
  }

  Widget _plank(QuestThemeData theme, {bool narrow = false}) {
    return Container(
      decoration: BoxDecoration(
        color: theme.platformColor,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: theme.platformAccent, width: 2),
      ),
      child: Center(
        child: Container(
          height: 2,
          margin: const EdgeInsets.symmetric(horizontal: 6),
          color: Colors.black26,
        ),
      ),
    );
  }

  Widget _stone(QuestThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [theme.platformAccent, theme.platformColor],
        ),
        borderRadius: BorderRadius.circular(100),
        boxShadow: const [
          BoxShadow(color: Colors.black38, blurRadius: 6, offset: Offset(0, 3)),
        ],
      ),
    );
  }

  Widget _crumblingRock(QuestThemeData theme) {
    return Stack(
      alignment: Alignment.center,
      children: [
        _stone(theme),
        if (justLanded || broken)
          CustomPaint(
            size: Size(size, size * 0.5),
            painter: _CrackPainter(),
          ),
      ],
    );
  }

  Widget _lilyPad(QuestThemeData theme) {
    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        Container(
          decoration: BoxDecoration(
            color: theme.platformColor,
            shape: BoxShape.circle,
            border: Border.all(color: theme.platformAccent, width: 2),
            boxShadow: const [
              BoxShadow(color: Colors.black26, blurRadius: 5, offset: Offset(0, 2)),
            ],
          ),
        ),
        Container(
          width: 8,
          height: 8,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
        ),
        if (justLanded)
          AnimatedOpacity(
            opacity: 0.0,
            duration: const Duration(milliseconds: 500),
            child: Container(
              width: size * 1.6,
              height: size * 0.9,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withAlpha(150), width: 2),
              ),
            ),
          ),
      ],
    );
  }

  Widget _cloud(QuestThemeData theme) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          decoration: BoxDecoration(
            color: theme.platformColor,
            borderRadius: BorderRadius.circular(100),
            boxShadow: [
              BoxShadow(
                  color: Colors.white.withAlpha(200),
                  blurRadius: 10,
                  spreadRadius: 1),
            ],
          ),
        ),
        Positioned(
          left: size * 0.12,
          top: -size * 0.12,
          child: Container(
            width: size * 0.4,
            height: size * 0.4,
            decoration: BoxDecoration(
                color: theme.platformColor, shape: BoxShape.circle),
          ),
        ),
        Positioned(
          right: size * 0.12,
          top: -size * 0.1,
          child: Container(
            width: size * 0.32,
            height: size * 0.32,
            decoration: BoxDecoration(
                color: theme.platformColor, shape: BoxShape.circle),
          ),
        ),
      ],
    );
  }
}

class _CrackPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black54
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;
    final path = Path()
      ..moveTo(size.width * 0.3, size.height * 0.1)
      ..lineTo(size.width * 0.5, size.height * 0.5)
      ..lineTo(size.width * 0.35, size.height * 0.9)
      ..moveTo(size.width * 0.5, size.height * 0.5)
      ..lineTo(size.width * 0.75, size.height * 0.7);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
