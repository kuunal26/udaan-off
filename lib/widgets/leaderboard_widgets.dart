import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class LeaderboardListItem extends StatelessWidget {
  final int rank;
  final String name;
  final int score;
  final String sport;
  final String role;

  const LeaderboardListItem({
    super.key,
    required this.rank,
    required this.name,
    required this.score,
    required this.sport,
    required this.role,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      color: Colors.white.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Text(
          '#$rank',
          style: GoogleFonts.oswald(
            fontSize: 22,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        title: Text(
          name,
          style: GoogleFonts.lato(color: Colors.white, fontSize: 18),
        ),
        trailing: Text(
          score.toString(),
          style: GoogleFonts.oswald(
            fontSize: 22,
            color: Colors.yellow.shade600,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          '$sport - $role',
          style: GoogleFonts.lato(color: Colors.white70),
        ),
      ),
    );
  }
}

class CurrentUserRank extends StatelessWidget {
  final Map<String, dynamic> userData;

  const CurrentUserRank({super.key, required this.userData});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      margin: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.green.shade900,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.yellow.shade600, width: 2),
      ),
      child: Column(
        children: [
          Text(
            'Your Rank',
            style: GoogleFonts.oswald(fontSize: 24, color: Colors.white),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Text(
                '#${userData['rank']}',
                style: GoogleFonts.oswald(
                  fontSize: 36,
                  color: Colors.yellow.shade600,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Score: ${userData['score']}',
                    style: GoogleFonts.lato(color: Colors.white, fontSize: 18),
                  ),
                  Text(
                    'Best Attempt',
                    style: GoogleFonts.lato(color: Colors.white70),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
