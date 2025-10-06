
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:video_player/video_player.dart';
import 'dart:io';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'package:udaan/widgets/score_ring.dart';
import 'package:udaan/services/pose_analysis_service.dart';
import 'package:udaan/widgets/pose_painter.dart';

class AnalysisScreen extends StatefulWidget {
  final String videoPath;

  const AnalysisScreen({super.key, required this.videoPath});

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> {
  late VideoPlayerController _videoPlayerController;
  Map<String, dynamic>? _analysis;
  bool _isAnalyzing = true;
  int _currentPoseIndex = 0;

  @override
  void initState() {
    super.initState();
    _videoPlayerController = VideoPlayerController.file(File(widget.videoPath))
      ..initialize().then((_) {
        setState(() {});
        _videoPlayerController.play();
        _videoPlayerController.setLooping(true);
        _videoPlayerController.addListener(() {
          final int currentFrame = (_videoPlayerController.value.position.inMilliseconds / 40).round();
          if (currentFrame != _currentPoseIndex) {
            setState(() {
              _currentPoseIndex = currentFrame;
            });
          }
        });
      });
    _analyzeVideo();
  }

  Future<void> _analyzeVideo() async {
    final PoseAnalysisService analysisService = PoseAnalysisService();
    final Map<String, dynamic> analysis = await analysisService.analyzeVideo(widget.videoPath);
    setState(() {
      _analysis = analysis;
      _isAnalyzing = false;
    });
  }

  @override
  void dispose() {
    _videoPlayerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Analysis', style: GoogleFonts.oswald()),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/dashboard'),
        ),
      ),
      backgroundColor: const Color(0xFF121212),
      body: _isAnalyzing
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_videoPlayerController.value.isInitialized)
                      AspectRatio(
                        aspectRatio: _videoPlayerController.value.aspectRatio,
                        child: Stack(
                          children: [
                            VideoPlayer(_videoPlayerController),
                            if (_analysis != null && _analysis!['poses'].isNotEmpty && _currentPoseIndex < _analysis!['poses'].length)
                              CustomPaint(
                                painter: PosePainter(
                                  [_analysis!['poses'][_currentPoseIndex]],
                                  _videoPlayerController.value.size,
                                  InputImageRotation.rotation0deg,
                                ),
                                size: _videoPlayerController.value.size,
                              ),
                          ],
                        ),
                      )
                    else
                      const Center(child: CircularProgressIndicator()),
                    const SizedBox(height: 24),
                    if (_analysis != null) _buildScoreSection(),
                    const SizedBox(height: 24),
                    if (_analysis != null) _buildFeedbackSection(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildScoreSection() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.grey.shade900,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ScoreRing(score: (_analysis!['score'] as int).toDouble()),
        ],
      ),
    );
  }

  Widget _buildFeedbackSection() {
    final List<String> feedback = _analysis!['feedback'].split('\n');
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.grey.shade900,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Feedback',
            style: GoogleFonts.oswald(fontSize: 24, color: Colors.white),
          ),
          const SizedBox(height: 16),
          for (final String line in feedback)
            if (line.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Text(
                  line,
                  style: GoogleFonts.lato(color: Colors.white70, fontSize: 16, height: 1.5),
                ),
              ),
        ],
      ),
    );
  }
}
