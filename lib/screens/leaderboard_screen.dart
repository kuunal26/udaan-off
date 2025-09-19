import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:udaan/widgets/leaderboard_widgets.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  _LeaderboardScreenState createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  late Future<Map<String, dynamic>> _data;

  @override
  void initState() {
    super.initState();
    _data = _fetchData();
  }

  Future<Map<String, dynamic>> _fetchData() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return {'leaderboard': [], 'currentUserRank': null};
    }

    final leaderboardData = await _getLeaderboardData();
    final currentUserRank = await _getCurrentUserRank(user.uid, leaderboardData);

    return {
      'leaderboard': leaderboardData,
      'currentUserRank': currentUserRank,
    };
  }

  Future<List<Map<String, dynamic>>> _getLeaderboardData() async {
    final attemptsSnapshot = await FirebaseFirestore.instance
        .collectionGroup('attempts')
        .orderBy('score', descending: true)
        .limit(10)
        .get();

    if (attemptsSnapshot.docs.isEmpty) {
      return [];
    }

    final userIds = attemptsSnapshot.docs
        .map((doc) => doc.reference.parent.parent!.id)
        .toSet()
        .toList();

    final usersSnapshot = await FirebaseFirestore.instance
        .collection('users')
        .where(FieldPath.documentId, whereIn: userIds)
        .get();

    final usersData = {for (var doc in usersSnapshot.docs) doc.id: doc.data()};

    return attemptsSnapshot.docs.map((attemptDoc) {
      final attemptData = attemptDoc.data();
      final userId = attemptDoc.reference.parent.parent!.id;
      final userData = usersData[userId];

      return {
        'userId': userId,
        'score': attemptData['score'],
        'userName': userData?['name'] ?? 'Anonymous',
        'userSport': userData?['sport'] ?? '',
        'userRole': userData?['role'] ?? '',
      };
    }).toList();
  }

  Future<Map<String, dynamic>?> _getCurrentUserRank(
      String userId, List<Map<String, dynamic>> leaderboard) async {
    final userRankInLeaderboard = leaderboard.indexWhere((d) => d['userId'] == userId);
    if (userRankInLeaderboard != -1) {
      return {
        'rank': userRankInLeaderboard + 1,
        'score': leaderboard[userRankInLeaderboard]['score'],
      };
    }

    final userAttempts = await FirebaseFirestore.instance
        .collection('performances')
        .doc(userId)
        .collection('attempts')
        .orderBy('score', descending: true)
        .limit(1)
        .get();

    if (userAttempts.docs.isEmpty) {
      return null;
    }

    final topScore = userAttempts.docs.first.data()['score'];

    final allAttempts = await FirebaseFirestore.instance.collectionGroup('attempts').get();
    final higherScores = allAttempts.docs.where((d) => d.data()['score'] > topScore).length;

    return {
      'rank': higherScores + 1,
      'score': topScore,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green.shade800,
      appBar: AppBar(
        title: Text('Leaderboard', style: GoogleFonts.oswald()),
        backgroundColor: Colors.green.shade700,
        elevation: 0,
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _data,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData ||
              (snapshot.data!['leaderboard'] as List).isEmpty) {
            return Center(
              child: Text(
                'No scores yet!',
                style: GoogleFonts.lato(color: Colors.white, fontSize: 18),
              ),
            );
          }

          final leaderboard = snapshot.data!['leaderboard'] as List<Map<String, dynamic>>;
          final currentUserRank = snapshot.data!['currentUserRank'] as Map<String, dynamic>?;

          return CustomScrollView(
            slivers: [
              if (currentUserRank != null)
                SliverToBoxAdapter(
                  child: CurrentUserRank(userData: currentUserRank),
                ),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final data = leaderboard[index];
                    return LeaderboardListItem(
                      rank: index + 1,
                      name: data['userName'],
                      score: data['score'],
                      sport: data['userSport'],
                      role: data['userRole'],
                    );
                  },
                  childCount: leaderboard.length,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
