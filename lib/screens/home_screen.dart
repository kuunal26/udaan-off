import 'package:flutter/material.dart';
import 'package:udaan/screens/video_gallery_screen.dart';
import 'package:udaan/screens/pose_analysis_screen.dart';
import 'package:file_picker/file_picker.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Udaan'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const VideoGalleryScreen(),
                  ),
                );
              },
              child: const Text('Open Video Gallery'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                final result = await FilePicker.platform.pickFiles(
                  type: FileType.video,
                  allowMultiple: false,
                );

                if (result != null && result.files.single.path != null) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PoseAnalysisScreen(
                        videoPath: result.files.single.path!,
                      ),
                    ),
                  );
                }
              },
              child: const Text('Analyze a Video'),
            ),
          ],
        ),
      ),
    );
  }
}
