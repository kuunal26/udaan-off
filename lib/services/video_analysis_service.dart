import 'dart:io';
import 'dart:math';
import 'dart:developer' as developer; // Import dart:developer
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'package:path_provider/path_provider.dart';
import 'package:udaan/services/pose_detection_service.dart';
import 'package:video_player/video_player.dart';
import 'package:video_thumbnail/video_thumbnail.dart';

class VideoAnalysisService {
  final PoseDetectionService _poseDetectionService = PoseDetectionService();

  Future<Map<String, dynamic>> analyzeVideo(String videoPath) async {
    developer.log('Starting video analysis for: $videoPath', name: 'VideoAnalysisService');
    try {
      final List<Pose> poses = await _extractAndProcessFrames(videoPath);
      developer.log('Extracted ${poses.length} poses.', name: 'VideoAnalysisService');
      final Map<String, double> averageAngles = _calculateAverageAngles(poses);
      developer.log('Calculated average angles: $averageAngles', name: 'VideoAnalysisService');
      final int score = _calculateScore(averageAngles);
      developer.log('Calculated score: $score', name: 'VideoAnalysisService');
      final String feedback = _getFeedback(averageAngles);
      developer.log('Generated feedback: $feedback', name: 'VideoAnalysisService');

      return {
        'score': score,
        'feedback': feedback,
        'poses': poses,
      };
    } catch (e, s) {
      developer.log('Error during video analysis: $e', name: 'VideoAnalysisService', error: e, stackTrace: s);
      rethrow;
    }
  }

  Future<List<Pose>> _extractAndProcessFrames(String videoPath) async {
    developer.log('Extracting and processing frames for video: $videoPath', name: 'VideoAnalysisService');
    final List<Pose> poses = [];
    final tempDir = await getTemporaryDirectory();
    final videoPlayerController = VideoPlayerController.file(File(videoPath));
    await videoPlayerController.initialize();
    developer.log('Video player initialized.', name: 'VideoAnalysisService');

    const int fpsForAnalysis = 10; // Analyze 10 frames per second
    final int videoDurationMs = videoPlayerController.value.duration.inMilliseconds;
    final int totalFramesToProcess = (videoDurationMs * fpsForAnalysis / 1000).round();
    final double intervalMs = 1000 / fpsForAnalysis;
    developer.log('Video duration: ${videoDurationMs}ms, Total frames to process: $totalFramesToProcess, Interval: ${intervalMs}ms', name: 'VideoAnalysisService');

    for (int i = 0; i < totalFramesToProcess; i++) {
      final int timeMs = (i * intervalMs).round();
      developer.log('Processing frame $i at ${timeMs}ms', name: 'VideoAnalysisService');
      final String? thumbnailPath = await VideoThumbnail.thumbnailFile(
        video: videoPath,
        thumbnailPath: tempDir.path,
        imageFormat: ImageFormat.JPEG,
        timeMs: timeMs,
        quality: 75,
      );

      if (thumbnailPath != null) {
        developer.log('Thumbnail generated at: $thumbnailPath', name: 'VideoAnalysisService');
        final inputImage = InputImage.fromFilePath(thumbnailPath);
        final List<Pose> detectedPoses = await _poseDetectionService.processImage(inputImage);
        if (detectedPoses.isNotEmpty) {
          poses.add(detectedPoses.first);
          developer.log('Pose detected for frame $i', name: 'VideoAnalysisService');
        } else {
          developer.log('No pose detected for frame $i', name: 'VideoAnalysisService', level: 800);
        }
        await File(thumbnailPath).delete();
      } else {
        developer.log('Failed to generate thumbnail for frame $i', name: 'VideoAnalysisService', level: 900);
      }
    }

    videoPlayerController.dispose();
    developer.log('Finished extracting and processing frames.', name: 'VideoAnalysisService');
    return poses;
  }

  Map<String, double> _calculateAverageAngles(List<Pose> poses) {
    developer.log('Calculating average angles...', name: 'VideoAnalysisService');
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
    developer.log('Finished calculating average angles for $validFrames valid frames.', name: 'VideoAnalysisService');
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
    developer.log('Calculating score...', name: 'VideoAnalysisService');
    // Example scoring logic, can be customized for specific exercises
    final double leftElbowScore = _scoreAngle(angles['leftElbow']!, 170, 20);
    final double rightElbowScore = _scoreAngle(angles['rightElbow']!, 170, 20);
    final double leftKneeScore = _scoreAngle(angles['leftKnee']!, 160, 30);
    final double rightKneeScore = _scoreAngle(angles['rightKnee']!, 160, 30);

    final double totalScore = (leftElbowScore + rightElbowScore + leftKneeScore + rightKneeScore) / 4;
    developer.log('Final score calculated: ${totalScore.clamp(0, 100).toInt()}', name: 'VideoAnalysisService');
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
    developer.log('Generating feedback...', name: 'VideoAnalysisService');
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
    developer.log('VideoAnalysisService disposed.', name: 'VideoAnalysisService');
  }
}
