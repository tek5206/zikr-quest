import 'dart:math';
import 'package:flutter/material.dart';

/// Ortasında büyük bir sayı gösteren, dolan bir ilerleme çemberi.
/// v1: sade CustomPainter. Faz 3'te Lottie ile zenginleştirilecek.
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

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textColor = textColorOverride;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size(size, size),
            painter: _RingPainter(
              progress: progress,
              trackColor: trackColorOverride ?? scheme.surfaceContainerHighest,
              progressColor: progressColorOverride ?? scheme.primary,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$count',
                style: Theme.of(context)
                    .textTheme
                    .displayMedium
                    ?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
              ),
              Text(
                '/ $target',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: textColor != null
                          ? textColor.withAlpha(191)
                          : scheme.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color trackColor;
  final Color progressColor;

  _RingPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final strokeWidth = size.width * 0.07;
    final center = size.center(Offset.zero);
    final radius = (size.width - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    final sweep = 2 * pi * progress.clamp(0, 1);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2,
      sweep,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.progressColor != progressColor;
}
