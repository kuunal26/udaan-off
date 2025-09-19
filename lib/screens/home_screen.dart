import 'package:flutter/material.dart';
import 'package:udaan/screens/video_gallery_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Udaan'),
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const VideoGalleryScreen()),
            );
          },
          child: const Text('Open Video Gallery'),
        ),
      ),
    );
  }
}
