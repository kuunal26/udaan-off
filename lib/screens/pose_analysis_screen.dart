import 'dart:io';

import 'package:flutter/material.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'package:udaan/services/video_analysis_service.dart';
import 'package:udaan/widgets/pose_painter.dart';
import 'package:video_player/video_player.dart';

class PoseAnalysisScreen extends StatefulWidget {
  final String videoPath;

  const PoseAnalysisScreen({super.key, required this.videoPath});

  @override
  State<PoseAnalysisScreen> createState() => _PoseAnalysisScreenState();
}

class _PoseAnalysisScreenState extends State<PoseAnalysisScreen> {
  late VideoPlayerController _controller;
  late Future<void> _initializeVideoPlayerFuture;
  late Future<Map<String, dynamic>> _analysisResult;
  final VideoAnalysisService _videoAnalysisService = VideoAnalysisService();

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.file(File(widget.videoPath));
    _initializeVideoPlayerFuture = _controller.initialize();
    _controller.setLooping(true);
    _analysisResult = _videoAnalysisService.analyzeVideo(widget.videoPath);
  }

  @override
  void dispose() {
    _controller.dispose();
    _videoAnalysisService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pose Analysis'),
      ),
      body: FutureBuilder(
        future: _initializeVideoPlayerFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            return Column(
              children: [
                AspectRatio(
                  aspectRatio: _controller.value.aspectRatio,
                  child: Stack(
                    children: [
                      VideoPlayer(_controller),
                      FutureBuilder<Map<String, dynamic>>(
                        future: _analysisResult,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState == ConnectionState.done) {
                            final poses = snapshot.data!['poses'] as List<Pose>;
                            return CustomPaint(
                              painter: PosePainter(
                                poses: poses,
                                imageSize: _controller.value.size,
                              ),
                            );
                          } else {
                            return const SizedBox.shrink();
                          }
                        },
                      ),
                    ],
                  ),
                ),
                FutureBuilder<Map<String, dynamic>>(
                  future: _analysisResult,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.done) {
                      final score = snapshot.data!['score'];
                      final feedback = snapshot.data!['feedback'];
                      return Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          children: [
                            Text('Score: $score', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 16),
                            Text(feedback, style: const TextStyle(fontSize: 18)),
                          ],
                        ),
                      );
                    } else {
                      return const Center(child: CircularProgressIndicator());
                    }
                  },
                ),
              ],
            );
          } else {
            return const Center(child: CircularProgressIndicator());
          }
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          setState(() {
            if (_controller.value.isPlaying) {
              _controller.pause();
            } else {
              _controller.play();
            }
          });
        },
        child: Icon(
          _controller.value.isPlaying ? Icons.pause : Icons.play_arrow,
        ),
      ),
    );
  }
}
