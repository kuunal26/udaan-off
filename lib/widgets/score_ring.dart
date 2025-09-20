import 'dart:math';
import 'package:flutter/material.dart';

class ScoreRing extends StatelessWidget {
  final double score;
  final double size;

  const ScoreRing({required this.score, required this.size, super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _ScoreRingPainter(score),
      child: Center(
        child: Text(
          score.toStringAsFixed(1),
          style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: size * 0.3),
        ),
      ),
    );
  }
}

class _ScoreRingPainter extends CustomPainter {
  final double score;

  _ScoreRingPainter(this.score);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const strokeWidth = 15.0;

    // Background ring
    final backgroundPaint = Paint()
      ..color = Colors.grey.withAlpha(77) // Correct way to set opacity
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, backgroundPaint);

    // Score ring
    final scorePaint = Paint()
      ..color = Color.lerp(Colors.red, Colors.green, score / 100)!
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    const startAngle = -pi / 2;
    final sweepAngle = 2 * pi * (score / 100);
    canvas.drawArc(Rect.fromCircle(center: center, radius: radius), startAngle, sweepAngle, false, scorePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
