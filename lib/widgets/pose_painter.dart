import 'package:flutter/material.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

class PosePainter extends CustomPainter {
  final List<Pose> poses;
  final Size imageSize;

  PosePainter({required this.poses, required this.imageSize});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.red
      ..strokeWidth = 5;

    for (final pose in poses) {
      for (final landmark in pose.landmarks.values) {
        // Scale the landmark coordinates to the widget size
        final x = landmark.x * size.width / imageSize.width;
        final y = landmark.y * size.height / imageSize.height;

        canvas.drawCircle(Offset(x, y), 5, paint);
      }

      // Draw the connections between the landmarks
      final landmarkConnections = {
        PoseLandmarkType.leftShoulder: PoseLandmarkType.leftElbow,
        PoseLandmarkType.leftElbow: PoseLandmarkType.leftWrist,
        PoseLandmarkType.rightShoulder: PoseLandmarkType.rightElbow,
        PoseLandmarkType.rightElbow: PoseLandmarkType.rightWrist,
        PoseLandmarkType.leftShoulder: PoseLandmarkType.rightShoulder,
        PoseLandmarkType.leftHip: PoseLandmarkType.rightHip,
        PoseLandmarkType.leftShoulder: PoseLandmarkType.leftHip,
        PoseLandmarkType.rightShoulder: PoseLandmarkType.rightHip,
        PoseLandmarkType.leftHip: PoseLandmarkType.leftKnee,
        PoseLandmarkType.leftKnee: PoseLandmarkType.leftAnkle,
        PoseLandmarkType.rightHip: PoseLandmarkType.rightKnee,
        PoseLandmarkType.rightKnee: PoseLandmarkType.rightAnkle,
      };

      for (final connection in landmarkConnections.entries) {
        final startLandmark = pose.landmarks[connection.key]!;
        final endLandmark = pose.landmarks[connection.value]!;

        final startX = startLandmark.x * size.width / imageSize.width;
        final startY = startLandmark.y * size.height / imageSize.height;
        final endX = endLandmark.x * size.width / imageSize.width;
        final endY = endLandmark.y * size.height / imageSize.height;

        canvas.drawLine(Offset(startX, startY), Offset(endX, endY), paint);
      }
    }
  }

  @override
  bool shouldRepaint(PosePainter oldDelegate) {
    return oldDelegate.poses != poses;
  }
}
