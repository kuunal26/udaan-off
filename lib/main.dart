import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'services/pose_analysis_service.dart';
import 'services/feedback_service.dart';
import 'widgets/pose_painter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Udaan',
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: Colors.greenAccent,
        scaffoldBackgroundColor: const Color(0xFF121212),
        fontFamily: 'Roboto',
        textTheme: const TextTheme(
          displayLarge: TextStyle(fontSize: 72.0, fontWeight: FontWeight.bold, color: Colors.white),
          titleLarge: TextStyle(fontSize: 36.0, fontWeight: FontWeight.bold, color: Colors.white),
          bodyMedium: TextStyle(fontSize: 14.0, fontFamily: 'Hind', color: Colors.white70),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.greenAccent,
            foregroundColor: Colors.black,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
          ),
        ),
      ),
      home: const AnalysisScreen(),
    );
  }
}

class AnalysisScreen extends StatefulWidget {
  const AnalysisScreen({super.key});

  @override
  _AnalysisScreenState createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> {
  bool _isAnalyzing = false;
  String _feedback = "Ready to Analyze";
  double _score = 0.0;
  XFile? _video;
  VideoPlayerController? _controller;
  final PoseAnalysisService _poseAnalysisService = PoseAnalysisService();
  final FeedbackService _feedbackService = FeedbackService();
  List<Pose> _poses = [];
  Size _imageSize = Size.zero;
  int _currentFrame = 0;

  Future<void> _pickVideo() async {
    final ImagePicker picker = ImagePicker();
    final XFile? video = await picker.pickVideo(source: ImageSource.gallery);
    if (video != null) {
      _controller?.dispose();
      _controller = VideoPlayerController.file(File(video.path))
        ..initialize().then((_) {
          setState(() {});
          _controller!.play();
        });
    }
    setState(() {
      _video = video;
    });
  }

  void _analyzeVideo() async {
    if (_video == null) return;
    setState(() {
      _isAnalyzing = true;
      _feedback = "Analyzing...";
      _score = 0.0;
      _poses = [];
    });

    final analysisResult = await _poseAnalysisService.analyzeVideo(_video!);
    final feedback = _feedbackService.getFeedback(analysisResult);
    final score = _feedbackService.calculateScore(analysisResult);

    setState(() {
      _isAnalyzing = false;
      if (analysisResult.containsKey('error')) {
        _score = 0.0;
      } else {
        _score = score;
        _poses = analysisResult['poses'];
        _imageSize = Size(_controller!.value.size.width, _controller!.value.size.height);
      }
      _feedback = feedback;
    });
  }
  
  @override
  void dispose() {
    _controller?.dispose();
    _poseAnalysisService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Udaan - Cricket AI Coach', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            GestureDetector(
              onTap: _pickVideo,
              child: Container(
                width: 300,
                height: 200,
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.greenAccent, width: 2),
                ),
                child: _controller != null && _controller!.value.isInitialized
                    ? Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(13),
                            child: AspectRatio(
                              aspectRatio: _controller!.value.aspectRatio,
                              child: VideoPlayer(_controller!),
                            ),
                          ),
                          if (_poses.isNotEmpty)
                            CustomPaint(
                              painter: PosePainter(
                                  [_poses[_currentFrame]], _imageSize, InputImageRotation.rotation0deg),
                            ),
                        ],
                      )
                    : const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                             Icon(Icons.videocam, color: Colors.white54, size: 80),
                             SizedBox(height: 10),
                             Text("Tap to select a video", style: TextStyle(color: Colors.white70)),
                          ],
                        ),
                      ),
              ),
            ),
             if (_poses.isNotEmpty)
              Slider(
                value: _currentFrame.toDouble(),
                min: 0,
                max: _poses.length - 1.0,
                divisions: _poses.length - 1,
                label: _currentFrame.round().toString(),
                onChanged: (double value) {
                  setState(() {
                    _currentFrame = value.toInt();
                    _controller!.seekTo(Duration(seconds: _currentFrame));
                  });
                },
              ),
            const SizedBox(height: 40),
            if (_video != null)
              ElevatedButton(
                onPressed: _analyzeVideo,
                child: const Text('Analyze Video', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            const SizedBox(height: 40),
            if (_isAnalyzing)
              const CircularProgressIndicator(color: Colors.greenAccent)
            else if (_video != null) // Only show score/feedback if a video has been selected
              Column(
                children: [
                  Text('Score: ${_score.toStringAsFixed(1)}', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30.0),
                    child: Text(
                      _feedback,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 16),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
