import 'dart:io';
import 'dart:math';
import 'package:ffmpeg_kit_flutter/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter/return_code.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

class PoseAnalysisService {
  final PoseDetector _poseDetector = PoseDetector(options: PoseDetectorOptions());

  Future<List<Pose>> getPoses(InputImage inputImage) async {
    return await _poseDetector.processImage(inputImage);
  }

  Future<Map<String, dynamic>> analyzeVideo(XFile videoFile) async {
    final tempDir = await getTemporaryDirectory();
    final framesDir = Directory('${tempDir.path}/frames');
    if (await framesDir.exists()) {
      await framesDir.delete(recursive: true);
    }
    await framesDir.create();

    final command = '-i ${videoFile.path} -vf fps=1 ${framesDir.path}/frame-%03d.png';
    final session = await FFmpegKit.execute(command);
    final returnCode = await session.getReturnCode();

    if (ReturnCode.isSuccess(returnCode)) {
      final frameFiles = await framesDir.list().toList();
      final allPoses = <Pose>[];

      for (final frameFile in frameFiles) {
        final inputImage = InputImage.fromFilePath(frameFile.path);
        final poses = await getPoses(inputImage);
        if (poses.isNotEmpty) {
          allPoses.add(poses.first);
        }
      }

      if (allPoses.isNotEmpty) {
        final elbowAngles = allPoses.map((pose) => calculateElbowAngle(pose)).toList();
        final averageElbowAngle = elbowAngles.reduce((a, b) => a + b) / elbowAngles.length;

        final kneeAngles = allPoses.map((pose) => calculateKneeAngle(pose)).toList();
        final averageKneeAngle = kneeAngles.reduce((a, b) => a + b) / kneeAngles.length;

        final backStraightness = allPoses.map((pose) => isBackStraight(pose)).toList();
        final averageBackStraightness = backStraightness.where((e) => e).length / backStraightness.length;

        return {
          'poses': allPoses,
          'averageElbowAngle': averageElbowAngle,
          'elbowAngles': elbowAngles,
          'averageKneeAngle': averageKneeAngle,
          'kneeAngles': kneeAngles,
          'averageBackStraightness': averageBackStraightness,
          'backStraightness': backStraightness,
        };
      } else {
        return {'error': 'No poses detected in the video.'};
      }
    } else {
      return {'error': 'Failed to extract frames from the video.'};
    }
  }

  double calculateAngle(PoseLandmark p1, PoseLandmark p2, PoseLandmark p3) {
    final dx1 = p1.x - p2.x;
    final dy1 = p1.y - p2.y;
    final dx2 = p3.x - p2.x;
    final dy2 = p3.y - p2.y;
    final angle = atan2(dy1, dx1) - atan2(dy2, dx2);
    return (angle * 180 / pi).abs();
  }

  double calculateElbowAngle(Pose pose) {
    final leftShoulder = pose.landmarks[PoseLandmarkType.leftShoulder];
    final leftElbow = pose.landmarks[PoseLandmarkType.leftElbow];
    final leftWrist = pose.landmarks[PoseLandmarkType.leftWrist];

    if (leftShoulder != null && leftElbow != null && leftWrist != null) {
      return calculateAngle(leftShoulder, leftElbow, leftWrist);
    }
    return 0.0;
  }

  double calculateKneeAngle(Pose pose) {
    final leftHip = pose.landmarks[PoseLandmarkType.leftHip];
    final leftKnee = pose.landmarks[PoseLandmarkType.leftKnee];
    final leftAnkle = pose.landmarks[PoseLandmarkType.leftAnkle];

    if (leftHip != null && leftKnee != null && leftAnkle != null) {
      return calculateAngle(leftHip, leftKnee, leftAnkle);
    }
    return 0.0;
  }

  bool isBackStraight(Pose pose) {
    final leftShoulder = pose.landmarks[PoseLandmarkType.leftShoulder];
    final leftHip = pose.landmarks[PoseLandmarkType.leftHip];

    if (leftShoulder != null && leftHip != null) {
      return (leftShoulder.x - leftHip.x).abs() < 30; // A simple check for vertical alignment
    }
    return false;
  }

  void dispose() {
    _poseDetector.close();
  }
}
