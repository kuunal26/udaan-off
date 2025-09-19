import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:udaan/screens/leaderboard_screen.dart';
import 'package:udaan/screens/profile_screen.dart';
import 'package:udaan/screens/record_video_screen.dart';
import 'package:udaan/widgets/home_screen_widgets.dart';
import 'package:udaan/services/background_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Future<void> _recordVideo() async {
    final videoPath = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const RecordVideoScreen()),
    );

    if (videoPath == null) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    BackgroundService.scheduleVideoAnalysis(videoPath, user.uid);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text(
              'Video upload and analysis scheduled. You can close the app.')),
    );
  }

  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0:
        return _buildDashboard();
      case 1:
        return const LeaderboardScreen();
      case 2:
        return const ProfileScreen();
      default:
        return _buildDashboard();
    }
  }

  Widget _buildDashboard() {
    final user = FirebaseAuth.instance.currentUser;
    final userDoc =
        FirebaseFirestore.instance.collection('users').doc(user!.uid);

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          backgroundColor: Colors.green.shade700,
          expandedHeight: 200.0,
          floating: false,
          pinned: true,
          flexibleSpace: FlexibleSpaceBar(
            title: Text('Udaan Dashboard', style: GoogleFonts.oswald()),
            background: UserProfileHeader(userDocument: userDoc),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Your Last 5 Attempts',
              style: GoogleFonts.oswald(fontSize: 22, color: Colors.white),
            ),
          ),
        ),
        PerformanceList(user: user),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green.shade800,
      body: _buildBody(),
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton.extended(
              onPressed: _recordVideo,
              label: Text('Record Video', style: GoogleFonts.lato()),
              icon: const Icon(Icons.videocam),
              backgroundColor: Colors.white,
              foregroundColor: Colors.green.shade800,
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.leaderboard),
            label: 'Leaderboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Colors.green.shade700,
        unselectedItemColor: Colors.grey.shade600,
        onTap: _onItemTapped,
        backgroundColor: Colors.white,
      ),
    );
  }
}
