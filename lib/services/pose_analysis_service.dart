import 'dart:io';
import 'dart:math';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_player/video_player.dart';
import 'package:video_thumbnail/video_thumbnail.dart';

class PoseAnalysisService {
  final PoseDetector _poseDetector = PoseDetector(options: PoseDetectorOptions());

  Future<Map<String, dynamic>> analyzeVideo(String videoPath) async {
    final List<Pose> poses = [];
    final VideoPlayerController videoPlayerController = VideoPlayerController.file(File(videoPath));
    await videoPlayerController.initialize();

    final Directory tempDir = await getTemporaryDirectory();
    final String tempPath = tempDir.path;

    final int frameCount = (videoPlayerController.value.duration.inMilliseconds / 40).round();

    double totalElbowAngle = 0;
    double totalKneeAngle = 0;
    double totalBackStraightness = 0;
    int validFrames = 0;

    for (int i = 0; i < frameCount; i++) {
      final int timeMs = i * 40;
      final String? framePath = await VideoThumbnail.thumbnailFile(
        video: videoPath,
        thumbnailPath: tempPath,
        imageFormat: ImageFormat.PNG,
        timeMs: timeMs,
        quality: 100,
      );

      if (framePath != null) {
        final InputImage inputImage = InputImage.fromFilePath(framePath);
        final List<Pose> detectedPoses = await _poseDetector.processImage(inputImage);
        if (detectedPoses.isNotEmpty) {
          final Pose pose = detectedPoses.first;
          poses.add(pose);

          final elbowAngle = _calculateElbowAngle(pose);
          final kneeAngle = _calculateKneeAngle(pose);
          final backStraightness = _calculateBackStraightness(pose);

          if (elbowAngle != null && kneeAngle != null && backStraightness != null) {
            totalElbowAngle += elbowAngle;
            totalKneeAngle += kneeAngle;
            totalBackStraightness += backStraightness;
            validFrames++;
          }
        }
      }
    }

    await videoPlayerController.dispose();

    final double avgElbowAngle = validFrames > 0 ? totalElbowAngle / validFrames : 0;
    final double avgKneeAngle = validFrames > 0 ? totalKneeAngle / validFrames : 0;
    final double avgBackStraightness = validFrames > 0 ? totalBackStraightness / validFrames : 0;

    final String feedback = _generateFeedback(avgElbowAngle, avgKneeAngle, avgBackStraightness);
    final int score = _calculateScore(avgElbowAngle, avgKneeAngle, avgBackStraightness);

    return {
      'score': score,
      'feedback': feedback,
      'poses': poses,
    };
  }

  double? _calculateElbowAngle(Pose pose) {
    final landmark1 = pose.landmarks[PoseLandmarkType.leftShoulder]!;
    final landmark2 = pose.landmarks[PoseLandmarkType.leftElbow]!;
    final landmark3 = pose.landmarks[PoseLandmarkType.leftWrist]!;
    return _getAngle(landmark1, landmark2, landmark3);
  }

  double? _calculateKneeAngle(Pose pose) {
    final landmark1 = pose.landmarks[PoseLandmarkType.leftHip]!;
    final landmark2 = pose.landmarks[PoseLandmarkType.leftKnee]!;
    final landmark3 = pose.landmarks[PoseLandmarkType.leftAnkle]!;
    return _getAngle(landmark1, landmark2, landmark3);
  }

  double? _calculateBackStraightness(Pose pose) {
    final landmark1 = pose.landmarks[PoseLandmarkType.leftShoulder]!;
    final landmark2 = pose.landmarks[PoseLandmarkType.leftHip]!;
    final landmark3 = pose.landmarks[PoseLandmarkType.leftAnkle]!;
    return _getAngle(landmark1, landmark2, landmark3);
  }

  double _getAngle(PoseLandmark first, PoseLandmark mid, PoseLandmark last) {
    final radians = atan2(last.y - mid.y, last.x - mid.x) - atan2(first.y - mid.y, first.x - mid.x);
    double degrees = radians * 180 / pi;
    if (degrees > 180.0) {
      degrees = 360.0 - degrees;
    }
    return degrees.abs();
  }

  String _generateFeedback(double elbow, double knee, double back) {
    String feedback = '';
    if (elbow >= 170) {
      feedback += 'Excellent elbow extension! Perfect form.\n';
    } else if (elbow >= 150) {
      feedback += 'Good elbow extension. Aim for a bit straighter.\n';
    } else {
      feedback += 'Focus on extending your front elbow more for better form.\n';
    }

    if (knee >= 160) {
      feedback += 'Great knee bend!\n';
    } else if (knee >= 130) {
      feedback += 'Good knee bend. Try to get a little lower.\n';
    } else {
      feedback += 'Bend your front knee more to stabilize your stance.\n';
    }

    if (back >= 175) {
      feedback += 'Perfectly straight back! Great posture!\n';
    } else if (back >= 165) {
      feedback += 'Good back posture. Keep it straight.\n';
    } else {
      feedback += 'Try to keep your back straighter to avoid injury.\n';
    }

    return feedback;
  }

  double _scoreAngle(double angle, double optimalAngle, double maxDeviation) {
    final double deviation = (angle - optimalAngle).abs();
    if (deviation > maxDeviation) {
      return 0;
    }
    return 100 * (1 - (deviation / maxDeviation));
  }

  int _calculateScore(double elbow, double knee, double back) {
    // Optimal angles for a hypothetical pose (e.g., a lunge)
    const double optimalElbow = 175.0;
    const double optimalKnee = 150.0;
    const double optimalBack = 170.0;

    // Calculate scores based on deviation from optimal angles
    final double elbowScore = _scoreAngle(elbow, optimalElbow, 30);
    final double kneeScore = _scoreAngle(knee, optimalKnee, 40);
    final double backScore = _scoreAngle(back, optimalBack, 20);

    // Weighted average for the total score
    final double totalScore = (elbowScore * 0.4) + (kneeScore * 0.3) + (backScore * 0.3);

    return totalScore.clamp(0, 100).toInt();
  }

  void dispose() {
    _poseDetector.close();
  }
}
