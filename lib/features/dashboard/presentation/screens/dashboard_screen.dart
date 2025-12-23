import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:udaan/features/dashboard/presentation/widgets/progress_chart.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final DatabaseReference _databaseRef = FirebaseDatabase.instance.ref();
  StreamSubscription<DatabaseEvent>? _analysisSubscription;
  List<Map<String, dynamic>> _analysisData = [];
  double _averageScore = 0;

  @override
  void initState() {
    super.initState();
    _fetchAnalysisData();
  }

  void _fetchAnalysisData() {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      _analysisSubscription = _databaseRef
          .child('users/${user.uid}/analysis')
          .orderByChild('timestamp')
          .onValue
          .listen((event) {
        if (event.snapshot.exists) {
          final data = Map<String, dynamic>.from(event.snapshot.value as Map);
          final analysisList = data.entries.map((e) {
            final value = Map<String, dynamic>.from(e.value as Map);
            value['key'] = e.key;
            return value;
          }).toList();

          analysisList.sort((a, b) => b['timestamp'].compareTo(a['timestamp']));

          double totalScore = 0;
          for (var item in analysisList) {
            totalScore += item['score'] ?? 0;
          }

          setState(() {
            _analysisData = analysisList;
            _averageScore = analysisList.isNotEmpty ? totalScore / analysisList.length : 0;
          });
        }
      });
    }
  }

  Future<void> _showVideoSourceDialog() async {
    await showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: <Widget>[
            ListTile(
              leading: const Icon(Icons.videocam),
              title: const Text('Record a new video'),
              onTap: () {
                Navigator.of(context).pop();
                context.go('/record');
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Upload from gallery'),
              onTap: () async {
                Navigator.of(context).pop();
                final pickedFile = await ImagePicker().pickVideo(source: ImageSource.gallery);
                if (pickedFile != null) {
                  context.go('/preview', extra: pickedFile.path);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100], 
      appBar: AppBar(
        title: Image.asset(
          'assets/videos/udaanlogo.png', // Path to your logo
          height: 40,
        ), 
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              context.go('/');
            },
            tooltip: 'Logout',
          ),
        ],
      ),
      body: _analysisData.isEmpty
          ? _buildEmptyState()
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Your Progress', style: GoogleFonts.roboto(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 200,
                    child: ProgressChart(analysisData: _analysisData),
                  ),
                  const SizedBox(height: 24),
                  _buildSummaryCards(),
                  const SizedBox(height: 24),
                  Text('Recent Activity', style: GoogleFonts.roboto(fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  _buildRecentActivityList(),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showVideoSourceDialog,
        icon: const Icon(Icons.add),
        label: const Text('New Session'),
        backgroundColor: Colors.deepPurple,
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.analytics_outlined, size: 80, color: Colors.grey),
          const SizedBox(height: 20),
          Text(
            'No analysis yet',
            style: GoogleFonts.roboto(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Text(
            'Start a new session to see your progress',
            style: GoogleFonts.roboto(fontSize: 16, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCards() {
    return Row(
      children: [
        Expanded(
          child: Card(
            elevation: 4,
            shadowColor: Colors.deepPurple.withOpacity(0.2),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Text('Average Score', style: GoogleFonts.roboto(fontSize: 16, color: Colors.grey[600])),
                  const SizedBox(height: 8),
                  Text(
                    _averageScore.toStringAsFixed(1),
                    style: GoogleFonts.roboto(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.deepPurple),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Card(
            elevation: 4,
            shadowColor: Colors.green.withOpacity(0.2),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Text('Total Sessions', style: GoogleFonts.roboto(fontSize: 16, color: Colors.grey[600])),
                  const SizedBox(height: 8),
                  Text(
                    _analysisData.length.toString(),
                    style: GoogleFonts.roboto(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.green),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRecentActivityList() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _analysisData.length,
      itemBuilder: (context, index) {
        final item = _analysisData[index];
        final timestamp = DateTime.fromMillisecondsSinceEpoch(item['timestamp']);
        return Card(
          elevation: 2,
          margin: const EdgeInsets.symmetric(vertical: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.deepPurple.shade100,
              child: Text(item['score'].toString(), style: GoogleFonts.roboto(fontWeight: FontWeight.bold, color: Colors.deepPurple)),
            ),
            title: Text('Session on ${timestamp.day}/${timestamp.month}/${timestamp.year}', style: GoogleFonts.roboto(fontWeight: FontWeight.w600)),
            subtitle: Text('Score: ${item['score']}', style: GoogleFonts.roboto()),
            trailing: IconButton(
              icon: const Icon(Icons.play_arrow, color: Colors.deepPurple),
              onPressed: () => context.go('/preview', extra: item['videoPath']),
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _analysisSubscription?.cancel();
    super.dispose();
  }
}
