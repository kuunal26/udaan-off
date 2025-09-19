import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

class PoseDetectionService {
  final PoseDetector _poseDetector;

  PoseDetectionService() : _poseDetector = PoseDetector(options: PoseDetectorOptions());

  Future<List<Pose>> processImage(InputImage inputImage) async {
    try {
      final poses = await _poseDetector.processImage(inputImage);
      return poses;
    } catch (e) {
      print(e.toString());
      return [];
    }
  }

  void close() {
    _poseDetector.close();
  }
}
