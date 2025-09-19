import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:udaan/screens/pose_analysis_screen.dart';

class PoseRecorderScreen extends StatefulWidget {
  const PoseRecorderScreen({super.key});

  @override
  State<PoseRecorderScreen> createState() => _PoseRecorderScreenState();
}

class _PoseRecorderScreenState extends State<PoseRecorderScreen> {
  late CameraController _controller;
  late Future<void> _initializeControllerFuture;
  bool _isRecording = false;
  int _countdown = 3;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    final cameras = await availableCameras();
    final firstCamera = cameras.first;

    _controller = CameraController(
      firstCamera,
      ResolutionPreset.medium,
    );

    _initializeControllerFuture = _controller.initialize();
  }

  @override
  void dispose() {
    _controller.dispose();
    _timer?.cancel();
    super.dispose();
  }

  void _startCountdown() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdown > 1) {
        setState(() {
          _countdown--;
        });
      } else {
        _timer?.cancel();
        _toggleRecording();
      }
    });
  }

  Future<void> _toggleRecording() async {
    if (_isRecording) {
      final video = await _controller.stopVideoRecording();
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PoseAnalysisScreen(videoPath: video.path),
        ),
      );
    } else {
      await _controller.startVideoRecording();
    }

    setState(() {
      _isRecording = !_isRecording;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pose Recorder'),
      ),
      body: FutureBuilder<void>(
        future: _initializeControllerFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            return Stack(
              children: [
                CameraPreview(_controller),
                if (_timer != null && _timer!.isActive)
                  Center(
                    child: Text(
                      '$_countdown',
                      style: const TextStyle(
                        fontSize: 100,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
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
          if (_isRecording) {
            _toggleRecording();
          } else if (_timer == null || !_timer!.isActive) {
            _startCountdown();
          }
        },
        child: Icon(_isRecording ? Icons.stop : Icons.videocam),
      ),
    );
  }
}
