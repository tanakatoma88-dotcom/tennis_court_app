// lib/widgets/bracket_match_card.dart
import 'package:flutter/material.dart';
import '../models/match_model.dart' as app;

class BracketMatchCard extends StatelessWidget {
  final app.Match? match;
  final VoidCallback? onTap; // Changed from onEdit to onTap
  final bool isWinner;

  const BracketMatchCard({
    super.key,
    this.match,
    this.onTap,
    this.isWinner = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isWinner) {
      return _buildWinnerCard(context);
    }

    // Use InkWell to make the whole card tappable
    return InkWell(
      onTap: onTap, // The tap action for the entire card
      borderRadius: BorderRadius.circular(8),
      child: Card(
        elevation: 2,
        color: Colors.black.withOpacity(0.6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: Colors.white.withOpacity(0.3)),
        ),
        child: Container(
          width: 180,
          padding: const EdgeInsets.all(8.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPlayerRow(match?.player1Name, match?.winnerId != null && match?.winnerId == match?.player1Id),
              const Divider(height: 8, color: Colors.white24),
              _buildPlayerRow(match?.player2Name, match?.winnerId != null && match?.winnerId == match?.player2Id),
              // Display score and an edit icon if the match is complete
              if (match?.winnerId != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          match?.score ?? '',
                          style: const TextStyle(color: Colors.white70, fontSize: 12),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Icon(Icons.edit, color: Colors.blue.shade300, size: 16),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlayerRow(String? playerName, bool isWinner) {
    if (playerName == null) {
      return const Text('TBD', style: TextStyle(color: Colors.white54, fontStyle: FontStyle.italic));
    }
    return Text(
      playerName,
      style: TextStyle(
        color: isWinner ? Colors.greenAccent : Colors.white,
        fontWeight: isWinner ? FontWeight.bold : FontWeight.normal,
        fontSize: 14,
      ),
      overflow: TextOverflow.ellipsis,
    );
  }

  Widget _buildWinnerCard(BuildContext context) {
    final winnerName = match?.winnerId == match?.player1Id ? match?.player1Name : match?.player2Name;
    return Card(
      elevation: 4,
      color: Colors.green.shade900.withOpacity(0.8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: Colors.greenAccent, width: 2),
      ),
      child: Container(
        width: 200,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.emoji_events, color: Colors.amber, size: 32),
            const SizedBox(height: 8),
            Text(
              winnerName ?? 'CHAMPION',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
