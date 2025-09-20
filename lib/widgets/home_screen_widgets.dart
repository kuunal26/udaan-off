import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:udaan/screens/analysis_screen.dart';

class UserProfileHeader extends StatelessWidget {
  final DocumentReference userDocument;

  const UserProfileHeader({super.key, required this.userDocument});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DocumentSnapshot>(
      future: userDocument.get(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final userData = snapshot.data!.data() as Map<String, dynamic>;
        return Container(
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.green.shade600, Colors.green.shade800],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome, ${userData['name'] ?? 'Athlete'}!',
                style: GoogleFonts.oswald(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${userData['sport']} - ${userData['role']}',
                style: GoogleFonts.lato(
                  fontSize: 18,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class PerformanceList extends StatelessWidget {
  final User user;
  const PerformanceList({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('performances')
          .doc(user.uid)
          .collection('attempts')
          .orderBy('timestamp', descending: true)
          .limit(5)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return SliverToBoxAdapter(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: Text(
                  'No attempts yet. Record a video to get started!',
                  style: GoogleFonts.lato(color: Colors.white, fontSize: 16),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }
        return SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              var doc = snapshot.data!.docs[index];
              var data = doc.data() as Map<String, dynamic>;
              return PerformanceCard(data: data);
            },
            childCount: snapshot.data!.docs.length,
          ),
        );
      },
    );
  }
}

class PerformanceCard extends StatelessWidget {
  final Map<String, dynamic> data;

  const PerformanceCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      color: Colors.white10,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AnalysisScreen(
                analysis: data,
                videoPath: 'videos/pose.mp4', // Dummy video path
              ),
            ),
          );
        },
        leading: const Icon(Icons.videocam, color: Colors.white, size: 40),
        title: Text(
          'Score: ${data['score']}',
          style: GoogleFonts.oswald(fontSize: 20, color: Colors.white),
        ),
        subtitle: Text(
          data['feedback'] ?? 'No feedback yet',
          style: GoogleFonts.lato(color: Colors.white70),
        ),
        trailing: Text(
          data['timestamp'] != null
              ? (data['timestamp'] as Timestamp)
                  .toDate()
                  .toString()
                  .split(' ')[0]
              : '',
          style: GoogleFonts.lato(color: Colors.white70, fontSize: 12),
        ),
      ),
    );
  }
}
