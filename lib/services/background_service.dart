import 'package:workmanager/workmanager.dart';
import 'package:udaan/services/video_analysis_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';
import 'dart:developer' as developer;


void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    if (task == "videoAnalysisTask") {
      final videoPath = inputData!['videoPath'];
      final userId = inputData['userId'];

      try {
        // 1. Analyze the video
        final analysisService = VideoAnalysisService();
        final analysisResult = await analysisService.analyzeVideo(videoPath);

        // 2. Upload video to Firebase Storage
        final storageRef = FirebaseStorage.instance
            .ref()
            .child('videos/${DateTime.now().millisecondsSinceEpoch}');
        final uploadTask = storageRef.putFile(File(videoPath));
        final snapshot = await uploadTask.whenComplete(() => {});
        final videoUrl = await snapshot.ref.getDownloadURL();

        // 3. Save the results to Firestore
        await FirebaseFirestore.instance
            .collection('performances')
            .doc(userId)
            .collection('attempts')
            .add({
          'score': analysisResult['score'],
          'feedback': analysisResult['feedback'],
          'timestamp': FieldValue.serverTimestamp(),
          'videoUrl': videoUrl,
        });

        return Future.value(true);
      } catch (e, s) {
        developer.log('Background analysis failed', error: e, stackTrace: s);
        return Future.value(false);
      }
    }
    return Future.value(false);
  });
}

class BackgroundService {
  static Future<void> initialize() async {
    await Workmanager().initialize(
      callbackDispatcher,
      isInDebugMode: true, // Set to false in production
    );
  }

  static void scheduleVideoAnalysis(String videoPath, String userId) {
    Workmanager().registerOneOffTask(
      DateTime.now().millisecondsSinceEpoch.toString(), // Unique task name
      "videoAnalysisTask",
      inputData: <String, dynamic>{
        'videoPath': videoPath,
        'userId': userId,
      },
      constraints: Constraints(
        networkType: NetworkType.connected,
      ),
      backoffPolicy: BackoffPolicy.exponential,
    );
  }
}
