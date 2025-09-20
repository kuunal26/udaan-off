import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:udaan/screens/pose_analysis_screen.dart';

class VideoGalleryScreen extends StatefulWidget {
  const VideoGalleryScreen({super.key});

  @override
  State<VideoGalleryScreen> createState() => _VideoGalleryScreenState();
}

class _VideoGalleryScreenState extends State<VideoGalleryScreen> {
  final List<String> _assetVideos = [];

  @override
  void initState() {
    super.initState();
    _loadVideos();
  }

  Future<void> _loadVideos() async {
    final manifestContent =
        await DefaultAssetBundle.of(context).loadString('AssetManifest.json');
    final Map<String, dynamic> manifestMap = json.decode(manifestContent);
    final videoPaths = manifestMap.keys
        .where((String key) => key.startsWith('assets/videos/'))
        .toList();

    if (mounted) {
      setState(() {
        _assetVideos.clear();
        _assetVideos.addAll(videoPaths);
      });
    }
  }

  Future<void> _analyzeAssetVideo(String assetPath) async {
    try {
      final ByteData data = await rootBundle.load(assetPath);
      final Directory tempDir = await getTemporaryDirectory();
      final String tempPath = tempDir.path;
      final String fileName = path.basename(assetPath);
      final File tempFile = File('$tempPath/$fileName');

      await tempFile.writeAsBytes(data.buffer.asUint8List(), flush: true);

      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PoseAnalysisScreen(
              videoPath: tempFile.path,
            ),
          ),
        );
      }
    } catch (e) {
      print('Error loading asset video: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading video: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Video Gallery'),
      ),
      body: _assetVideos.isEmpty
          ? const Center(child: Text('No videos found in assets/videos.'))
          : GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 4,
                mainAxisSpacing: 4,
              ),
              itemCount: _assetVideos.length,
              itemBuilder: (context, index) {
                final videoAssetPath = _assetVideos[index];
                final videoName = path.basename(videoAssetPath);

                return GestureDetector(
                  onTap: () => _analyzeAssetVideo(videoAssetPath),
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Container(color: Colors.grey[800]),
                        const Center(
                          child: Icon(
                            Icons.play_circle_outline,
                            color: Colors.white,
                            size: 50.0,
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          child: Container(
                            color: Colors.black.withOpacity(0.6),
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              videoName,
                              style: const TextStyle(color: Colors.white),
                              textAlign: TextAlign.center,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
