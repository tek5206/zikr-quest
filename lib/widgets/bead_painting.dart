import 'dart:math';

import 'package:flutter/material.dart';

/// The glass tasbih beads and tassel, shared by the counter's [ProgressRing]
/// and the home screen's bead charts so that both look like one tasbih.

Color _mix(Color a, Color b, double t) => Color.lerp(a, b, t)!;

/// An uncounted bead and the tassel on the counter screen.
const beadBaseColor = Color(0xFF2E6F63);

/// Marker beads (the imam bead on top, the separator above the tassel) are
/// this much bigger than the rest.
const _markerBeadScale = 1.32;

/// Beads on the ring: a classic 33-bead tasbih, whatever the target is.
const tasbihBeadCount = 33;

/// Height of a tasbih relative to its width; the extra is for the tassel.
const tasbihHeightFactor = 1.16;

/// Draws a whole tasbih of the given [width]: two thin frame lines, the ring
/// of beads clockwise from the top, and the tassel. [paintBead] draws bead
/// `index`. Returns the radius of the inner frame line, inside which the
/// caller is free to draw.
double paintTasbih(
  Canvas canvas,
  double width, {
  required Color frameColor,
  required void Function(int index, Offset center, double radius) paintBead,
  Color tasselColor = beadBaseColor,
  double tasselSwingAngle = 0,
}) {
  final center = Offset(width / 2, width / 2);
  final outerRadius = width / 2 - 2;
  final beadRadius = width * 0.044;
  final ringRadius = outerRadius - beadRadius - width * 0.012;
  final innerFrameRadius = ringRadius - beadRadius - width * 0.018;

  final frame = Paint()
    ..color = frameColor.withAlpha(46)
    ..style = PaintingStyle.stroke;
  canvas.drawCircle(center, outerRadius, frame..strokeWidth = max(1.0, width * 0.004));
  canvas.drawCircle(center, innerFrameRadius, frame..strokeWidth = max(1.0, width * 0.003));

  final bottomIndex = (tasbihBeadCount / 2).round();
  for (var i = 0; i < tasbihBeadCount; i++) {
    final angle = -pi / 2 + i * (2 * pi / tasbihBeadCount);
    final isMarker = i == 0 || i == bottomIndex;
    paintBead(
      i,
      center + Offset(cos(angle), sin(angle)) * ringRadius,
      isMarker ? beadRadius * _markerBeadScale : beadRadius,
    );
  }

  // Swings around the bead it hangs from, like a short pendulum.
  final tasselAngle = -pi / 2 + bottomIndex * (2 * pi / tasbihBeadCount);
  final anchor = center + Offset(cos(tasselAngle), sin(tasselAngle)) * ringRadius;
  canvas.save();
  canvas.translate(anchor.dx, anchor.dy);
  canvas.rotate(tasselSwingAngle);
  _paintTassel(canvas, Offset.zero, beadRadius * _markerBeadScale, tasselColor);
  canvas.restore();
  return innerFrameRadius;
}

void paintGlassBead(Canvas canvas, Offset center, double radius, Color base) {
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

/// The tassel hanging from the bead at [beadCenter].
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
