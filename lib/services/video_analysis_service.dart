import 'dart:io';
import 'dart:math';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'package:path_provider/path_provider.dart';
import 'package:udaan/services/pose_detection_service.dart';
import 'package:video_player/video_player.dart';
import 'package:video_thumbnail/video_thumbnail.dart';

class VideoAnalysisService {
  final PoseDetectionService _poseDetectionService = PoseDetectionService();

  Future<Map<String, dynamic>> analyzeVideo(String videoPath) async {
    final List<Pose> poses = await _extractAndProcessFrames(videoPath);
    final Map<String, double> averageAngles = _calculateAverageAngles(poses);
    final int score = _calculateScore(averageAngles);
    final String feedback = _getFeedback(averageAngles);

    return {
      'score': score,
      'feedback': feedback,
      'poses': poses,
    };
  }

  Future<List<Pose>> _extractAndProcessFrames(String videoPath) async {
    final List<Pose> poses = [];
    final tempDir = await getTemporaryDirectory();
    final videoPlayerController = VideoPlayerController.file(File(videoPath));
    await videoPlayerController.initialize();

    const int fpsForAnalysis = 10; // Analyze 10 frames per second
    final int videoDurationMs = videoPlayerController.value.duration.inMilliseconds;
    final int totalFramesToProcess = (videoDurationMs * fpsForAnalysis / 1000).round();
    final double intervalMs = 1000 / fpsForAnalysis;

    for (int i = 0; i < totalFramesToProcess; i++) {
      final int timeMs = (i * intervalMs).round();
      final String? thumbnailPath = await VideoThumbnail.thumbnailFile(
        video: videoPath,
        thumbnailPath: tempDir.path,
        imageFormat: ImageFormat.JPEG,
        timeMs: timeMs,
        quality: 75,
      );

      if (thumbnailPath != null) {
        final inputImage = InputImage.fromFilePath(thumbnailPath);
        final List<Pose> detectedPoses = await _poseDetectionService.processImage(inputImage);
        if (detectedPoses.isNotEmpty) {
          poses.add(detectedPoses.first);
        }
        await File(thumbnailPath).delete();
      }
    }

    videoPlayerController.dispose();
    return poses;
  }

  Map<String, double> _calculateAverageAngles(List<Pose> poses) {
    double totalLeftElbowAngle = 0;
    double totalRightElbowAngle = 0;
    double totalLeftKneeAngle = 0;
    double totalRightKneeAngle = 0;
    double totalLeftShoulderAngle = 0;
    double totalRightShoulderAngle = 0;
    int validFrames = 0;

    for (final pose in poses) {
      final leftElbow = _getAngle(pose, PoseLandmarkType.leftShoulder, PoseLandmarkType.leftElbow, PoseLandmarkType.leftWrist);
      final rightElbow = _getAngle(pose, PoseLandmarkType.rightShoulder, PoseLandmarkType.rightElbow, PoseLandmarkType.rightWrist);
      final leftKnee = _getAngle(pose, PoseLandmarkType.leftHip, PoseLandmarkType.leftKnee, PoseLandmarkType.leftAnkle);
      final rightKnee = _getAngle(pose, PoseLandmarkType.rightHip, PoseLandmarkType.rightKnee, PoseLandmarkType.rightAnkle);
      final leftShoulder = _getAngle(pose, PoseLandmarkType.leftElbow, PoseLandmarkType.leftShoulder, PoseLandmarkType.leftHip);
      final rightShoulder = _getAngle(pose, PoseLandmarkType.rightElbow, PoseLandmarkType.rightShoulder, PoseLandmarkType.rightHip);

      if (leftElbow != null && rightElbow != null && leftKnee != null && rightKnee != null && leftShoulder != null && rightShoulder != null) {
        totalLeftElbowAngle += leftElbow;
        totalRightElbowAngle += rightElbow;
        totalLeftKneeAngle += leftKnee;
        totalRightKneeAngle += rightKnee;
        totalLeftShoulderAngle += leftShoulder;
        totalRightShoulderAngle += rightShoulder;
        validFrames++;
      }
    }

    return {
      'leftElbow': validFrames > 0 ? totalLeftElbowAngle / validFrames : 0,
      'rightElbow': validFrames > 0 ? totalRightElbowAngle / validFrames : 0,
      'leftKnee': validFrames > 0 ? totalLeftKneeAngle / validFrames : 0,
      'rightKnee': validFrames > 0 ? totalRightKneeAngle / validFrames : 0,
      'leftShoulder': validFrames > 0 ? totalLeftShoulderAngle / validFrames : 0,
      'rightShoulder': validFrames > 0 ? totalRightShoulderAngle / validFrames : 0,
    };
  }

  double? _getAngle(Pose pose, PoseLandmarkType type1, PoseLandmarkType type2, PoseLandmarkType type3) {
    final landmark1 = pose.landmarks[type1];
    final landmark2 = pose.landmarks[type2];
    final landmark3 = pose.landmarks[type3];

    if (landmark1 != null && landmark2 != null && landmark3 != null) {
      final radians = atan2(landmark3.y - landmark2.y, landmark3.x - landmark2.x) - atan2(landmark1.y - landmark2.y, landmark1.x - landmark2.x);
      double degrees = radians * 180 / pi;
      if (degrees > 180.0) {
        degrees = 360.0 - degrees;
      }
      return degrees.abs();
    }
    return null;
  }

  int _calculateScore(Map<String, double> angles) {
    // Example scoring logic, can be customized for specific exercises
    final double leftElbowScore = _scoreAngle(angles['leftElbow']!, 170, 20);
    final double rightElbowScore = _scoreAngle(angles['rightElbow']!, 170, 20);
    final double leftKneeScore = _scoreAngle(angles['leftKnee']!, 160, 30);
    final double rightKneeScore = _scoreAngle(angles['rightKnee']!, 160, 30);

    final double totalScore = (leftElbowScore + rightElbowScore + leftKneeScore + rightKneeScore) / 4;
    return totalScore.clamp(0, 100).toInt();
  }

  double _scoreAngle(double angle, double optimalAngle, double maxDeviation) {
    final double deviation = (angle - optimalAngle).abs();
    if (deviation > maxDeviation) {
      return 0;
    }
    return 100 * (1 - (deviation / maxDeviation));
  }

  String _getFeedback(Map<String, double> angles) {
    String feedback = "";
    if (angles['leftElbow']! < 150) feedback += "Extend your left arm more.\n";
    if (angles['rightElbow']! < 150) feedback += "Extend your right arm more.\n";
    if (angles['leftKnee']! < 140) feedback += "Straighten your left leg more.\n";
    if (angles['rightKnee']! < 140) feedback += "Straighten your right leg more.\n";

    if (feedback.isEmpty) {
      return "Excellent form! Keep it up!";
    }
    return feedback;
  }

  void dispose() {
    _poseDetectionService.close();
  }
}
