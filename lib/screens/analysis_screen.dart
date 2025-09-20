import 'dart:io';
import 'dart:isolate';
import 'dart:developer' as developer;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';
import 'package:go_router/go_router.dart';
import '../services/pose_analysis_service.dart';
import '../widgets/score_ring.dart';

// Top-level function for the isolate
void runAnalysisInIsolate(Map<String, dynamic> args) async {
  final SendPort sendPort = args['sendPort'];
  final String videoPath = args['videoPath'];

  developer.log('Isolate: Started.', name: 'udaan.analysis');

  try {
    final PoseAnalysisService poseAnalysisService = PoseAnalysisService();

    developer.log('Isolate: Analyzing video at path: $videoPath', name: 'udaan.analysis');
    final result = await poseAnalysisService.analyzeVideoFromPath(videoPath);

    developer.log('Isolate: Analysis complete. Sending result.', name: 'udaan.analysis');
    sendPort.send(result);
  } catch (e, stack) {
    developer.log('Isolate: CRASH', name: 'udaan.analysis', error: e, stackTrace: stack);
    sendPort.send({'error': e.toString()});
  }
}

class AnalysisScreen extends StatefulWidget {
  const AnalysisScreen({super.key});

  @override
  AnalysisScreenState createState() => AnalysisScreenState();
}

class AnalysisScreenState extends State<AnalysisScreen> with SingleTickerProviderStateMixin {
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
    developer.log('AnalysisScreen: initState completed.', name: 'udaan.analysis');
  }

  Future<void> _pickVideo() async {
    developer.log('AnalysisScreen: _pickVideo called.', name: 'udaan.analysis');
    if (_isAnalyzing) {
      developer.log('AnalysisScreen: Analysis in progress, aborting video pick.', name: 'udaan.analysis');
      return;
    }
    final ImagePicker picker = ImagePicker();
    final XFile? video = await picker.pickVideo(source: ImageSource.gallery);

    if (video != null) {
      developer.log('AnalysisScreen: Video picked: ${video.path}', name: 'udaan.analysis');
      _controller?.dispose();
      _controller = VideoPlayerController.file(File(video.path))
        ..initialize().then((_) {
          developer.log('AnalysisScreen: VideoPlayerController initialized.', name: 'udaan.analysis');
          setState(() {
            _video = video;
            _feedback = "Ready to Analyze";
            _score = 0.0;
            _animationController.reset();
            _showAnalysisButton = true;
          });
          _controller!.play();
        });
    } else {
      developer.log('AnalysisScreen: No video picked.', name: 'udaan.analysis');
    }
  }

  void _analyzeVideo() async {
    developer.log('AnalysisScreen: _analyzeVideo called.', name: 'udaan.analysis');
    if (_video == null || _isAnalyzing) {
      developer.log('AnalysisScreen: No video or analysis already in progress. Aborting.', name: 'udaan.analysis');
      return;
    }

    setState(() {
      _isAnalyzing = true;
      _feedback = "Analyzing...";
      _animationController.reset();
      _showAnalysisButton = false;
    });

    final receivePort = ReceivePort();
    developer.log('AnalysisScreen: Spawning Isolate.', name: 'udaan.analysis');
    await Isolate.spawn(
      runAnalysisInIsolate,
      {
        'sendPort': receivePort.sendPort,
        'videoPath': _video!.path,
      },
      onError: receivePort.sendPort, // Send errors back to the main isolate
      onExit: receivePort.sendPort, // Send exit messages
    );

    receivePort.listen((message) {
      developer.log('AnalysisScreen: Message received from Isolate: $message', name: 'udaan.analysis');
      if (mounted) {
        if (message is! Map) {
          setState(() {
            _feedback = 'Analysis isolate failed unexpectedly.';
            _score = 0.0;
            _isAnalyzing = false;
            _showAnalysisButton = true;
          });
          return;
        }

        final analysisResult = message;
        if (analysisResult.containsKey('error')) {
          developer.log('AnalysisScreen: Isolate reported an error: ${analysisResult['error']}', name: 'udaan.analysis', error: analysisResult['error']);
          setState(() {
            _feedback = analysisResult['error'];
            _score = 0.0;
            _isAnalyzing = false;
            _showAnalysisButton = true;
          });
          return;
        }

        developer.log('AnalysisScreen: Analysis successful. Updating UI.', name: 'udaan.analysis');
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
    developer.log('AnalysisScreen: dispose called.', name: 'udaan.analysis');
    _controller?.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Image.asset('assets/videos/udaanlogo.png', height: 40),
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
          ),),
      ),
    );
  }
}
