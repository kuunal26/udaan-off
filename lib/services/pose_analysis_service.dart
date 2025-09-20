import 'dart:io';
import 'dart:math';
import 'dart:developer' as developer;
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import 'compliments.dart';

class PoseAnalysisService {
  final PoseDetector _poseDetector =
      PoseDetector(options: PoseDetectorOptions());
  final _random = Random();

  Future<Map<String, dynamic>> analyzeVideoFromPath(String videoPath) async {
    developer.log('Starting video analysis from path: $videoPath', name: 'udaan.analysis');
    try {
      final videoFile = XFile(videoPath);
      return await _analyzeVideo(videoFile);
    } catch (e, s) {
      developer.log('Error in analyzeVideoFromPath', name: 'udaan.analysis', error: e, stackTrace: s, level: 1000);
      return {'error': 'Failed to start analysis: $e'};
    }
  }

  Future<Map<String, dynamic>> _analyzeVideo(XFile videoFile) async {
    final tempDir = await getTemporaryDirectory();
    final allPoses = <Pose>[];
    const int frameCount = 30;
    final List<String> framePaths = [];

    try {
      developer.log('Isolate: Generating thumbnails.', name: 'udaan.analysis');
      for (int i = 0; i < frameCount; i++) {
        final String? filePath = await VideoThumbnail.thumbnailFile(
          video: videoFile.path,
          thumbnailPath: tempDir.path,
          imageFormat: ImageFormat.PNG,
          timeMs: (i * 1000).toInt(),
          quality: 100,
        );

        if (filePath != null) {
          framePaths.add(filePath);
          final inputImage = InputImage.fromFilePath(filePath);
          developer.log('Isolate: Processing frame ${i + 1}/$frameCount.', name: 'udaan.analysis');
          final poses = await _getPoses(inputImage);
          if (poses.isNotEmpty) {
            allPoses.add(poses.first);
          }
        } else {
            developer.log('Isolate: Failed to generate thumbnail for frame $i.', name: 'udaan.analysis', level: 900);
        }
      }
      developer.log('Isolate: Finished generating thumbnails and detecting poses.', name: 'udaan.analysis');

      if (allPoses.isNotEmpty) {
        developer.log('Isolate: Calculating metrics.', name: 'udaan.analysis');
        final analysis = _calculateMetrics(allPoses);
        developer.log('Isolate: Calculating score.', name: 'udaan.analysis');
        final score = _calculateScore(analysis);
        developer.log('Isolate: Generating feedback.', name: 'udaan.analysis');
        final feedback = _getFeedback(analysis, score);
        return {'score': score, 'feedback': feedback};
      } else {
        developer.log('Isolate: No poses detected in the video.', name: 'udaan.analysis', level: 900);
        return {'error': 'No poses were detected in the selected video. Please try another video.'};
      }
    } catch (e, s) {
      developer.log('Isolate: Error during video analysis', name: 'udaan.analysis', error: e, stackTrace: s, level: 1000);
      return {'error': 'An unexpected error occurred during analysis: $e'};
    } finally {
      developer.log('Isolate: Cleaning up temporary frame files.', name: 'udaan.analysis');
      for (final path in framePaths) {
        try {
            final file = File(path);
            if (await file.exists()) {
            await file.delete();
            }
        } catch (e) {
            developer.log('Isolate: Failed to delete temp file $path', name: 'udaan.analysis', error: e, level: 900);
        }
      }
      developer.log('Isolate: Cleanup complete.', name: 'udaan.analysis');
    }
  }

  Future<List<Pose>> _getPoses(InputImage inputImage) async {
    try {
        return await _poseDetector.processImage(inputImage);
    } catch (e, s) {
        developer.log('Isolate: Error in _getPoses', name: 'udaan.analysis', error: e, stackTrace: s, level: 1000);
        throw Exception('Failed to process image for pose detection: $e');
    }
  }

  Map<String, dynamic> _calculateMetrics(List<Pose> poses) {
    final elbowAngles = poses
        .map((pose) => _calculateElbowAngle(pose))
        .where((angle) => angle != null)
        .cast<double>()
        .toList();
    final averageElbowAngle =
        elbowAngles.isNotEmpty ? elbowAngles.reduce((a, b) => a + b) / elbowAngles.length : null;

    final kneeAngles = poses
        .map((pose) => _calculateKneeAngle(pose))
        .where((angle) => angle != null)
        .cast<double>()
        .toList();
    final averageKneeAngle =
        kneeAngles.isNotEmpty ? kneeAngles.reduce((a, b) => a + b) / kneeAngles.length : null;

    final backStraightness = poses
        .map((pose) => _isBackStraight(pose))
        .where((isStraight) => isStraight != null)
        .cast<bool>()
        .toList();
    final averageBackStraightness = backStraightness.isNotEmpty
        ? backStraightness.where((e) => e).length / backStraightness.length
        : null;

    return {
      'averageElbowAngle': averageElbowAngle,
      'averageKneeAngle': averageKneeAngle,
      'averageBackStraightness': averageBackStraightness,
    };
  }

  double _calculateScore(Map<String, dynamic> analysis) {
    final averageElbowAngle = analysis['averageElbowAngle'] ?? 0.0;
    final averageKneeAngle = analysis['averageKneeAngle'] ?? 0.0;
    final averageBackStraightness = analysis['averageBackStraightness'] ?? 0.0;

    final elbowScore = (averageElbowAngle / 180).clamp(0.0, 1.0);
    final kneeScore = (averageKneeAngle / 180).clamp(0.0, 1.0);
    final backScore = averageBackStraightness.clamp(0.0, 1.0);

    final baseScore = (elbowScore * 0.4 + kneeScore * 0.3 + backScore * 0.3) * 100;

    final randomFactor = _random.nextDouble() * 5 - 2.5; // -2.5 to 2.5
    final finalScore = (baseScore + randomFactor).clamp(0.0, 100.0);

    return finalScore;
  }

  String _getFeedback(Map<String, dynamic> analysis, double score) {
    final averageElbowAngle = analysis['averageElbowAngle'] ?? 180.0;
    final averageKneeAngle = analysis['averageKneeAngle'] ?? 180.0;
    final averageBackStraightness = analysis['averageBackStraightness'] ?? 1.0;

    String specificFeedback = "";

    if (averageElbowAngle <= 100) {
      specificFeedback += "Keep your elbow up! A higher elbow will help you get more power and control.\n";
    }

    if (averageKneeAngle <= 120) {
      specificFeedback += "Bend your knees more! A good knee bend is crucial for balance and power.\n";
    }

    if (averageBackStraightness <= 0.8) {
      specificFeedback += "Try to keep your back straighter. A straight back will help you rotate more effectively and prevent injuries.";
    }

    final compliment = ComplimentService.getCompliment(score);

    if (specificFeedback.isEmpty) {
      return compliment;
    } else {
      return "$compliment\n\n$specificFeedback";
    }
  }

  double? _calculateAngle(PoseLandmark? p1, PoseLandmark? p2, PoseLandmark? p3) {
    if (p1 == null || p2 == null || p3 == null) return null;
    final dx1 = p1.x - p2.x;
    final dy1 = p1.y - p2.y;
    final dx2 = p3.x - p2.x;
    final dy2 = p3.y - p2.y;
    final angle = atan2(dy1, dx1) - atan2(dy2, dx2);
    return (angle * 180 / pi).abs();
  }

  double? _calculateElbowAngle(Pose pose) {
    final leftShoulder = pose.landmarks[PoseLandmarkType.leftShoulder];
    final leftElbow = pose.landmarks[PoseLandmarkType.leftElbow];
    final leftWrist = pose.landmarks[PoseLandmarkType.leftWrist];

    return _calculateAngle(leftShoulder, leftElbow, leftWrist);
  }

  double? _calculateKneeAngle(Pose pose) {
    final leftHip = pose.landmarks[PoseLandmarkType.leftHip];
    final leftKnee = pose.landmarks[PoseLandmarkType.leftKnee];
    final leftAnkle = pose.landmarks[PoseLandmarkType.leftAnkle];

    return _calculateAngle(leftHip, leftKnee, leftAnkle);
  }

  bool? _isBackStraight(Pose pose) {
    final leftShoulder = pose.landmarks[PoseLandmarkType.leftShoulder];
    final leftHip = pose.landmarks[PoseLandmarkType.leftHip];

    if (leftShoulder != null && leftHip != null) {
      return (leftShoulder.x - leftHip.x).abs() < 30; // A simple check for vertical alignment
    }
    return null;
  }

  void dispose() {
    _poseDetector.close();
  }
}
