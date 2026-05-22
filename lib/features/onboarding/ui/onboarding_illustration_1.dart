import 'package:flutter/material.dart';

class OnboardingIllustration1 extends StatelessWidget {
  const OnboardingIllustration1({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: CustomPaint(painter: _PlantPainter()),
    );
  }
}

class _PlantPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;

    final handPaint = Paint()..color = const Color(0xFF9FE1CB);
    final potPaint = Paint()..color = const Color(0xFF085041);
    final whitePaint = Paint()..color = Colors.white;
    final stemPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.75)
      ..strokeWidth = w * 0.011
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    // ── Hands ──────────────────────────────────────────────────────────────
    _drawHand(canvas, handPaint, cx * 0.38, h * 0.72, w * 0.28, h * 0.075, -0.42);
    _drawHand(canvas, handPaint, w - cx * 0.38, h * 0.72, w * 0.28, h * 0.075, 0.42);

    // ── Pot body ────────────────────────────────────────────────────────────
    final rimY = h * 0.77;
    final potBot = h * 0.92;
    final rimHW = w * 0.12;   // rim half-width
    final baseHW = w * 0.085; // base half-width

    final potPath = Path()
      ..moveTo(cx - rimHW, rimY + h * 0.01)
      ..lineTo(cx - baseHW, potBot - h * 0.028)
      ..arcToPoint(
        Offset(cx + baseHW, potBot - h * 0.028),
        radius: Radius.circular(baseHW * 1.3),
        clockwise: false,
      )
      ..lineTo(cx + rimHW, rimY + h * 0.01)
      ..close();
    canvas.drawPath(potPath, potPaint);

    // ── Pot rim ─────────────────────────────────────────────────────────────
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(cx, rimY),
          width: rimHW * 2.5,
          height: h * 0.04,
        ),
        Radius.circular(h * 0.02),
      ),
      potPaint,
    );

    // ── Stem ────────────────────────────────────────────────────────────────
    canvas.drawLine(
      Offset(cx, rimY - h * 0.005),
      Offset(cx, h * 0.36),
      stemPaint,
    );

    // ── Leaves ──────────────────────────────────────────────────────────────
    // Center leaf — tall, upright
    _drawLeaf(canvas, whitePaint, cx, h * 0.36, w * 0.054, h * 0.22, 0.0);

    // Left leaf — shorter, angled left
    _drawLeaf(canvas, whitePaint, cx - w * 0.075, h * 0.50, w * 0.04, h * 0.165, -0.48);

    // Right leaf — shorter, angled right
    _drawLeaf(canvas, whitePaint, cx + w * 0.075, h * 0.50, w * 0.04, h * 0.165, 0.48);
  }

  /// Draws an oval leaf with [tip] at the top, height [h], half-width [hw],
  /// rotated by [angle] radians around its vertical center.
  void _drawLeaf(
    Canvas canvas,
    Paint paint,
    double tipX,
    double tipY,
    double hw,
    double leafH,
    double angle,
  ) {
    canvas.save();
    canvas.translate(tipX, tipY + leafH / 2);
    canvas.rotate(angle);
    final path = Path()
      ..moveTo(0, -leafH / 2) // tip (top)
      ..cubicTo(hw * 1.25, -leafH * 0.15, hw * 1.25, leafH * 0.15, 0, leafH / 2)
      ..cubicTo(-hw * 1.25, leafH * 0.15, -hw * 1.25, -leafH * 0.15, 0, -leafH / 2)
      ..close();
    canvas.drawPath(path, paint);
    canvas.restore();
  }

  /// Draws a pill-shaped hand rectangle centered at ([cx], [cy]),
  /// [w] wide × [h] tall, rotated [angle] radians.
  void _drawHand(
    Canvas canvas,
    Paint paint,
    double cx,
    double cy,
    double w,
    double h,
    double angle,
  ) {
    canvas.save();
    canvas.translate(cx, cy);
    canvas.rotate(angle);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: w, height: h),
        Radius.circular(h / 2),
      ),
      paint,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PlantPainter other) => false;
}
