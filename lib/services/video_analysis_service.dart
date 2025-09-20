import 'dart:io';
import 'dart:developer' as developer;
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'package:path_provider/path_provider.dart';
import 'package:udaan/services/pose_detection_service.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import 'package:video_player/video_player.dart';

class VideoAnalysisService {
  final PoseDetectionService _poseDetectionService = PoseDetectionService();

  Future<Map<String, dynamic>> analyzeVideo(String videoPath) async {
    final List<Pose> poses = await _extractAndProcessFrames(videoPath);

    // TODO: Implement scoring logic based on the detected poses

    // For now, return a dummy score and feedback.
    return {
      'score': 75,
      'feedback': 'Good form, but keep your head straight.',
      'poses': poses,
    };
  }

  Future<List<Pose>> _extractAndProcessFrames(String videoPath) async {
    final List<Pose> poses = [];
    final tempDir = await getTemporaryDirectory();
    final videoPlayerController = VideoPlayerController.file(File(videoPath));
    await videoPlayerController.initialize();

    final int duration = videoPlayerController.value.duration.inSeconds;

    for (int i = 0; i < duration; i++) {
      final String? thumbnailPath = await VideoThumbnail.thumbnailFile(
        video: videoPath,
        thumbnailPath: tempDir.path,
        imageFormat: ImageFormat.JPEG,
        timeMs: i * 1000,
        quality: 75,
      );

      if (thumbnailPath != null) {
        final inputImage = InputImage.fromFilePath(thumbnailPath);
        final List<Pose> detectedPoses = await _poseDetectionService.processImage(inputImage);
        poses.addAll(detectedPoses);

        // Clean up the thumbnail file
        try {
          await File(thumbnailPath).delete();
        } catch (e, stackTrace) {
          developer.log('Failed to delete thumbnail file', name: 'udaan.video_analysis', error: e, stackTrace: stackTrace);
        }
      }
    }

    videoPlayerController.dispose();
    return poses;
  }

  void dispose() {
    _poseDetectionService.close();
  }
}
