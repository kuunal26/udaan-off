import 'package:flutter/material.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

class PosePainter extends CustomPainter {
  final List<Pose> poses;
  final Size absoluteImageSize;
  final InputImageRotation rotation;

  PosePainter(this.poses, this.absoluteImageSize, this.rotation);

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8.0 // Increased stroke width for better visibility
      ..color = Colors.redAccent; // Changed to a more vibrant red

    final Paint leftPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0 // Increased stroke width
      ..color = Colors.red.shade400;

    final Paint rightPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0 // Increased stroke width
      ..color = Colors.red.shade700;

    final double scaleX = size.width / absoluteImageSize.width;
    final double scaleY = size.height / absoluteImageSize.height;

    for (final Pose pose in poses) {
      final Map<PoseLandmarkType, PoseLandmark> landmarks = pose.landmarks;

      // Draw all landmarks
      for (final landmark in landmarks.values) {
        canvas.drawCircle(
            Offset(landmark.x * scaleX, landmark.y * scaleY),
            4, // Increased landmark size
            paint);
      }

      void paintLine(PoseLandmarkType type1, PoseLandmarkType type2, Paint paintType) {
        final PoseLandmark? joint1 = landmarks[type1];
        final PoseLandmark? joint2 = landmarks[type2];
        if (joint1 != null && joint2 != null) {
          canvas.drawLine(
              Offset(joint1.x * scaleX, joint1.y * scaleY),
              Offset(joint2.x * scaleX, joint2.y * scaleY),
              paintType);
        }
      }

      //Draw arms
      paintLine(PoseLandmarkType.leftShoulder, PoseLandmarkType.leftElbow, leftPaint);
      paintLine(PoseLandmarkType.leftElbow, PoseLandmarkType.leftWrist, leftPaint);
      paintLine(PoseLandmarkType.rightShoulder, PoseLandmarkType.rightElbow, rightPaint);
      paintLine(PoseLandmarkType.rightElbow, PoseLandmarkType.rightWrist, rightPaint);

      //Draw Body
      paintLine(PoseLandmarkType.leftShoulder, PoseLandmarkType.rightShoulder, paint);
      paintLine(PoseLandmarkType.leftHip, PoseLandmarkType.rightHip, paint);
      paintLine(PoseLandmarkType.leftShoulder, PoseLandmarkType.leftHip, paint);
      paintLine(PoseLandmarkType.rightShoulder, PoseLandmarkType.rightHip, paint);

      //Draw legs
      paintLine(PoseLandmarkType.leftHip, PoseLandmarkType.leftKnee, leftPaint);
      paintLine(PoseLandmarkType.leftKnee, PoseLandmarkType.leftAnkle, leftPaint);
      paintLine(PoseLandmarkType.rightHip, PoseLandmarkType.rightKnee, rightPaint);
      paintLine(PoseLandmarkType.rightKnee, PoseLandmarkType.rightAnkle, rightPaint);
    }
  }

  @override
  bool shouldRepaint(covariant PosePainter oldDelegate) {
    return oldDelegate.poses != poses;
  }
}
