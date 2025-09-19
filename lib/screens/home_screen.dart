
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:udaan/services/auth_service.dart';
import 'package:udaan/services/ai_analysis_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'leaderboard_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ImagePicker _picker = ImagePicker();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  bool _isAnalyzing = false;

  Future<void> _analyzeVideo() async {
    final XFile? video = await _picker.pickVideo(source: ImageSource.gallery);
    if (video == null) return;

    setState(() {
      _isAnalyzing = true;
    });

    try {
      final user = _auth.currentUser;
      if (user == null) {
        setState(() => _isAnalyzing = false);
        return;
      }

      // Run the heavy analysis function in a background isolate.
      // This prevents the UI from freezing.
      final int score = await compute(analyzeVideoInBackground, video.path);

      // Check if the widget is still visible before updating the UI.
      if (!mounted) return;

      await _firestore.collection('scores').add({
        'userId': user.uid,
        'userEmail': user.email ?? 'Anonymous',
        'score': score,
        'timestamp': FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Analysis complete! Your score is $score')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('An error occurred: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isAnalyzing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context, listen: false);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => authService.signOut(),
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_isAnalyzing)
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 20),
                    Text('Analyzing video in background...'),
                    Text('This may take a moment.'),
                  ],
                ),
              )
            else
              ElevatedButton(
                onPressed: _analyzeVideo,
                child: const Text('Analyze Video'),
              ),
            const SizedBox(height: 20),
            ElevatedButton(
              // Disable the button while analysis is in progress
              onPressed: _isAnalyzing
                  ? null
                  : () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const LeaderboardScreen(),
                        ),
                      );
                    },
              child: const Text('View Leaderboard'),
            ),
          ],
        ),
      ),
    );
  }
}
