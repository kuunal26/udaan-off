import 'dart:io';
import 'dart:isolate';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import 'package:go_router/go_router.dart';
import '../services/pose_analysis_service.dart';
import '../widgets/score_ring.dart';

// Top-level function for the isolate
void _runAnalysisInIsolate(Map<String, dynamic> args) async {
  final SendPort sendPort = args['sendPort'];
  final String videoPath = args['videoPath'];
  final PoseAnalysisService poseAnalysisService = PoseAnalysisService();
  final result = await poseAnalysisService.analyzeVideoFromPath(videoPath);
  sendPort.send(result);
}

class AnalysisScreen extends StatefulWidget {
  const AnalysisScreen({super.key});

  @override
  _AnalysisScreenState createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> with SingleTickerProviderStateMixin {
  bool _isAnalyzing = false;
  String _feedback = "Ready to Analyze";
  double _score = 0.0;
  XFile? _video;
  VideoPlayerController? _controller;
  late AnimationController _animationController;
  late Animation<double> _animation;
  bool _showAnalysisButton = true;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _animation = CurvedAnimation(parent: _animationController, curve: Curves.easeInOut);
  }

  Future<void> _pickVideo() async {
    if (_isAnalyzing) return;
    final ImagePicker picker = ImagePicker();
    final XFile? video = await picker.pickVideo(source: ImageSource.gallery);
    if (video != null) {
      _controller?.dispose();
      _controller = VideoPlayerController.file(File(video.path))
        ..initialize().then((_) {
          setState(() {
            _video = video;
            _feedback = "Ready to Analyze";
            _score = 0.0;
            _animationController.reset();
            _showAnalysisButton = true;
          });
          _controller!.play();
        });
    }
  }

  void _analyzeVideo() async {
    if (_video == null || _isAnalyzing) return;

    setState(() {
      _isAnalyzing = true;
      _feedback = "Analyzing...";
      _animationController.reset();
      _showAnalysisButton = false;
    });

    final receivePort = ReceivePort();
    await Isolate.spawn(
      _runAnalysisInIsolate,
      {
        'sendPort': receivePort.sendPort,
        'videoPath': _video!.path,
      },
    );

    receivePort.listen((analysisResult) {
      if (mounted) {
        if (analysisResult.containsKey('error')) {
          setState(() {
            _feedback = analysisResult['error'];
            _score = 0.0;
            _isAnalyzing = false;
            _showAnalysisButton = true;
          });
          return;
        }

        setState(() {
          _score = analysisResult['score'] ?? 0.0;
          _feedback = analysisResult['feedback'] ?? "Analysis complete.";
          _animationController.forward();
          _isAnalyzing = false;
          _showAnalysisButton = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _controller?.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Image.asset('temp_videos/udaanlogo.png', height: 40),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/'),
        ),
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                GestureDetector(
                  onTap: _pickVideo,
                  child: Container(
                    width: double.infinity,
                    height: 250,
                    decoration: BoxDecoration(
                      color: Colors.black26,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.greenAccent, width: 2),
                    ),
                    child: _controller != null && _controller!.value.isInitialized
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(13),
                            child: AspectRatio(
                              aspectRatio: _controller!.value.aspectRatio,
                              child: VideoPlayer(_controller!),
                            ),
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
                const SizedBox(height: 30),
                if (_showAnalysisButton && _video != null)
                  ElevatedButton(
                    onPressed: _analyzeVideo,
                    child: const Text('Analyze Video', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                if (_isAnalyzing)
                  const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        CircularProgressIndicator(color: Colors.greenAccent),
                        SizedBox(height: 10),
                        Text("Analyzing in background...", style: TextStyle(color: Colors.white70)),
                      ],
                    ),
                  ),
                const SizedBox(height: 30),
                if (!_isAnalyzing)
                  FadeTransition(
                    opacity: _animation,
                    child: Column(
                      children: [
                         if (_score > 0)
                          AnimatedBuilder(
                            animation: _animation,
                            builder: (context, child) {
                              return ScoreRing(
                                score: _score * _animation.value,
                                size: 150,
                              );
                            },
                          ),
                        const SizedBox(height: 20),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20.0),
                          child: Text(
                            _feedback,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 16),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
