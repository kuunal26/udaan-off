import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'package:udaan/widgets/score_ring.dart';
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
  final ValueNotifier<Pose?> _currentPose = ValueNotifier(null);
  final DatabaseReference _databaseRef = FirebaseDatabase.instance.ref();

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.file(File(widget.videoPath));
    _initializeVideoPlayerFuture = _controller.initialize().then((_) {
      _controller.play(); // Auto-play the video
      setState(() {});
    });
    _controller.setLooping(true);
    _analysisResult = _videoAnalysisService.analyzeVideo(widget.videoPath);

    _analysisResult.then((result) {
      final poses = result['poses'] as List<Pose>;
      _controller.addListener(() {
        final int currentMillisecond = _controller.value.position.inMilliseconds;
        const int frameRate = 30; // Assuming 30 fps
        final int frameIndex = (currentMillisecond / (1000 / frameRate)).floor();

        if (frameIndex >= 0 && frameIndex < poses.length) {
          _currentPose.value = poses[frameIndex];
        } else {
          _currentPose.value = null;
        }
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _videoAnalysisService.dispose();
    _currentPose.dispose();
    super.dispose();
  }

  Future<void> _saveAnalysisResult(Map<String, dynamic> result) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await _databaseRef.child('users/${user.uid}/analysis').push().set({
          'videoPath': widget.videoPath,
          'score': result['score'],
          'feedback': result['feedback'],
          'timestamp': ServerValue.timestamp,
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Analysis saved successfully!')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save analysis: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pose Analysis'),
        actions: [
          IconButton(
            icon: const Icon(Icons.done),
            onPressed: () async {
              final result = await _analysisResult;
              await _saveAnalysisResult(result);
              if(mounted){
                context.go('/dashboard');
              }
            },
            tooltip: 'Save and Exit',
          ),
        ],
      ),
      body: FutureBuilder(
        future: _initializeVideoPlayerFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            return SingleChildScrollView(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      'Your pose is being analyzed in real-time. The skeleton overlay shows the detected pose, and your score is updated based on how well you match the ideal form.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                    ),
                  ),
                  AspectRatio(
                    aspectRatio: _controller.value.aspectRatio,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        VideoPlayer(_controller),
                        ValueListenableBuilder<Pose?>(
                          valueListenable: _currentPose,
                          builder: (context, pose, child) {
                            if (pose != null) {
                              return CustomPaint(
                                painter: PosePainter([pose], _controller.value.size, InputImageRotation.rotation0deg),
                                size: Size(_controller.value.size.width, _controller.value.size.height),
                              );
                            }
                            return const SizedBox.shrink();
                          },
                        ),
                      ],
                    ),
                  ),
                  FutureBuilder<Map<String, dynamic>>(
                    future: _analysisResult,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.done) {
                        if (snapshot.hasError) {
                          return Center(child: Text('Error: ${snapshot.error}'));
                        }
                        final score = snapshot.data!['score'] as int;
                        final feedback = snapshot.data!['feedback'] as String;
                        return Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              ScoreRing(score: score.toDouble()),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.only(left: 24.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('Feedback', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                                      const SizedBox(height: 8),
                                      Text(feedback, style: const TextStyle(fontSize: 16)),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      } else {
                        return const Padding(
                          padding: EdgeInsets.all(24.0),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                    },
                  ),
                ],
              ),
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
