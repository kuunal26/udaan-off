
import 'dart:io';
import 'dart:math';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'package:path_provider/path_provider.dart';
import 'package:udaan/services/pose_detection_service.dart';
import 'package:video_player/video_player.dart';
import 'package:video_thumbnail/video_thumbnail.dart';

class VideoAnalysisService {
  final PoseDetectionService _poseDetectionService = PoseDetectionService();
  final Random _random = Random();
  final List<String> _compliments = [
    "Excellent form! Your technique is flawless.",
    "Great job! Your posture is perfect.",
    "Fantastic work! Your alignment is spot-on.",
    "Amazing! Your balance is impeccable.",
    "Superb! You're a natural at this.",
    "Outstanding! Your control is impressive.",
    "Bravo! Your execution is top-notch.",
    "Wonderful! Your movements are so fluid.",
    "Impressive! Your focus is unwavering.",
    "Keep it up! Your dedication is showing.",
    "You're doing great! Your hard work is paying off.",
    "That's the way! Your consistency is key.",
    "Perfect! Your form is textbook.",
    "You've got it! Your muscle engagement is fantastic.",
    "Yes! Your core is strong and stable.",
    "Brilliant! Your flexibility is improving.",
    "Love it! Your energy is contagious.",
    "You're on fire! Your performance is electric.",
    "Stellar! You make it look easy.",
    "Magnificent! Your grace is undeniable.",
    "That’s how you do it! Your power is incredible.",
    "You’re a star! Your confidence shines through.",
    "Picture perfect! Your form is aesthetically pleasing.",
    "So smooth! Your transitions are seamless.",
    "Incredible! Your stamina is through the roof.",
    "You’re a machine! Your work ethic is inspiring.",
    "A-game level! You’re in the zone.",
    "That’s dedication! Your commitment is admirable.",
    "Pure talent! Your skills are remarkable.",
    "You’re a pro! Your technique is masterful.",
    "Just like that! Your precision is amazing.",
    "On point! Your accuracy is commendable.",
    "Unstoppable! Your drive is second to none.",
    "So strong! Your power is evident.",
    "That’s the spirit! Your enthusiasm is everything.",
    "You’re crushing it! Your performance is outstanding.",
    "Killing it! Your execution is fierce.",
    "Like a boss! Your command is total.",
    "Next level! You’re raising the bar.",
    "So inspiring! Your journey is motivating.",
    "You’re a warrior! Your resilience is incredible.",
    "That’s grit! Your determination is palpable.",
    "Pure gold! Your performance is priceless.",
    "Flawless! Your execution is without fault.",
    "So disciplined! Your focus is admirable.",
    "True champion! Your mindset is unbeatable.",
    "You’re a legend! Your legacy starts now.",
    "That’s the hustle! Your effort is unmatched.",
    "So much progress! Your growth is amazing to see.",
    "You’ve mastered it! Your skill is undeniable.",
    "Top tier! You’re among the best.",
    "Elite level! Your performance is exceptional.",
    "World-class! Your talent is global.",
    "Out of this world! Your ability is astronomical.",
    "So gifted! Your talent is a blessing.",
    "Truly special! Your ability is rare.",
    "One of a kind! Your style is unique.",
    "In a league of your own! You’re unparalleled.",
    "The total package! You have it all.",
    "So complete! Your skills are well-rounded.",
    "A true artist! Your movements are poetic.",
    "So elegant! Your form is beautiful.",
    "A pleasure to watch! Your performance is captivating.",
    "So engaging! Your energy is magnetic.",
    "You light up the room! Your presence is powerful.",
    "A true inspiration! You motivate everyone around you.",
    "So positive! Your attitude is infectious.",
    "You’re a leader! You set the standard.",
    "That’s how it’s done! You’re a great example.",
    "So knowledgeable! Your understanding is deep.",
    "A true student of the game! Your curiosity is commendable.",
    "Always learning! Your growth mindset is key.",
    "So coachable! Your willingness to learn is everything.",
    "A great listener! Your attention to detail is superb.",
    "So receptive! Your ability to adapt is impressive.",
    "A quick study! You pick things up so fast.",
    "So intuitive! Your instincts are spot-on.",
    "A natural leader! You inspire others to be better.",
    "So supportive! You lift everyone up.",
    "A true teammate! Your encouragement is invaluable.",
    "So reliable! You always deliver.",
    "A rock-solid performer! Your consistency is amazing.",
    "So dependable! You’re always on your game.",
    "A true professional! Your approach is methodical.",
    "So organized! Your preparation is impeccable.",
    "A master of your craft! Your expertise is evident.",
    "So skilled! Your ability is undeniable.",
    "A true technician! Your precision is masterful.",
    "So powerful! Your strength is awe-inspiring.",
    "A force to be reckoned with! Your presence is intimidating.",
    "So explosive! Your movements are dynamic.",
    "A true athlete! Your physical abilities are incredible.",
    "So agile! Your coordination is superb.",
    "A marvel of engineering! Your body is a finely tuned machine.",
    "So resilient! You bounce back from anything.",
    "A true fighter! Your spirit is unbreakable.",
    "So courageous! You’re not afraid to take risks.",
    "A true competitor! Your desire to win is unmatched.",
    "So driven! Your ambition is inspiring.",
    "A true visionary! Your creativity is groundbreaking."
  ];

  Future<Map<String, dynamic>> analyzeVideo(String videoPath) async {
    final List<Pose> poses = await _extractAndProcessFrames(videoPath);
    final int score = _calculateScore(poses);
    final String feedback = _getFeedback(score);

    return {
      'score': score,
      'feedback': feedback,
      'poses': poses,
    };
  }

  int _calculateScore(List<Pose> poses) {
    // This is a placeholder for a more sophisticated scoring algorithm.
    // For now, let's generate a random score.
    return 70 + _random.nextInt(31); // Random score between 70 and 100
  }

  String _getFeedback(int score) {
    if (score >= 95) {
      return _compliments[_random.nextInt(_compliments.length)];
    } else if (score >= 85) {
      final List<String> goodFeedback = [
        "Great job, but try to keep your back a little straighter.",
        "Almost perfect! Just a small adjustment in your stance needed.",
        "You're doing great! Focus on keeping your core engaged."
      ];
      return goodFeedback[_random.nextInt(goodFeedback.length)];
    } else {
      final List<String> improvementFeedback = [
        "Good start, but let's work on your balance.",
        "You're on the right track, but watch your posture.",
        "Keep practicing! Consistency is key to improvement."
      ];
      return improvementFeedback[_random.nextInt(improvementFeedback.length)];
    }
  }

  Future<List<Pose>> _extractAndProcessFrames(String videoPath) async {
    final List<Pose> poses = [];
    final tempDir = await getTemporaryDirectory();
    final videoPlayerController = VideoPlayerController.file(File(videoPath));
    await videoPlayerController.initialize();

    const int fpsForAnalysis = 30; // Analyze 30 frames per second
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
            poses.add(detectedPoses.first); // Add the first detected pose
        }
        await File(thumbnailPath).delete();
      }
    }

    videoPlayerController.dispose();
    return poses;
  }

  void dispose() {
    _poseDetectionService.close();
  }
}
