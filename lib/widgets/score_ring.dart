import 'dart:math';
import 'package:flutter/material.dart';

class ScoreRing extends StatelessWidget {
  final double score;

  const ScoreRing({super.key, required this.score});

  @override
  Widget build(BuildContext context) {
    final Color ringColor;
    if (score >= 80) {
      ringColor = Colors.greenAccent;
    } else if (score >= 60) {
      ringColor = Colors.orangeAccent;
    } else {
      ringColor = Colors.redAccent;
    }

    return SizedBox(
      width: 120,
      height: 120,
      child: CustomPaint(
        painter: _ScoreRingPainter(score, ringColor),
        child: Center(
          child: Text(
            '${score.toInt()}',
            style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}

class _ScoreRingPainter extends CustomPainter {
  final double score;
  final Color ringColor;

  _ScoreRingPainter(this.score, this.ringColor);

  @override
  void paint(Canvas canvas, Size size) {
    final Paint backgroundPaint = Paint()
      ..color = Colors.grey.shade300
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12;

    final Paint scorePaint = Paint()
      ..color = ringColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width / 2, size.height / 2) - 6;

    canvas.drawCircle(center, radius, backgroundPaint);

    final double sweepAngle = 2 * pi * (score / 100);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2, // Start at the top
      sweepAngle,
      false,
      scorePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
