import 'dart:io';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'package:path_provider/path_provider.dart';
import 'package:udaan/services/pose_detection_service.dart';
import 'package:video_thumbnail/video_thumbnail.dart';

class VideoAnalysisService {
  final PoseDetectionService _poseDetectionService = PoseDetectionService();

  Future<Map<String, dynamic>> analyzeVideo(String videoPath) async {
    final String? thumbnailPath = await _extractFrame(videoPath);
    List<Pose> poses = [];

    if (thumbnailPath != null) {
      final inputImage = InputImage.fromFilePath(thumbnailPath);
      poses = await _poseDetectionService.processImage(inputImage);
      // TODO: Implement scoring logic based on the detected poses
      print('Poses detected: ${poses.length}');

      // Clean up the thumbnail file
      try {
        await File(thumbnailPath).delete();
      } catch (e) {
        print('Failed to delete thumbnail file: $e');
      }
    }

    // For now, return a dummy score and feedback.
    return {
      'score': 75,
      'feedback': 'Good form, but keep your head straight.',
      'poses': poses,
    };
  }

  Future<String?> _extractFrame(String videoPath) async {
    final directory = await getTemporaryDirectory();
    final thumbnailPath = await VideoThumbnail.thumbnailFile(
      video: videoPath,
      thumbnailPath: directory.path,
      imageFormat: ImageFormat.JPEG,
      maxWidth: 128,
      quality: 25,
    );
    return thumbnailPath;
  }

  void dispose() {
    _poseDetectionService.close();
  }
}
