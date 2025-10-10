// lib/widgets/upcoming_matches_widget.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Import for date formatting
import 'package:tennis_court_app/services/database_service.dart'; // Import the simulated database service
import 'package:tennis_court_app/services/match_notifier.dart'; // Import the notifier
import '../models/match_model.dart';

class UpcomingMatchesWidget extends StatefulWidget {
  const UpcomingMatchesWidget({super.key});

  @override
  State<UpcomingMatchesWidget> createState() => _UpcomingMatchesWidgetState();
}

class _UpcomingMatchesWidgetState extends State<UpcomingMatchesWidget> {
  // A future to hold the fetched data
  late Future<List<Match>> _upcomingMatchesFuture;

  @override
  void initState() {
    super.initState();
    // Add a listener to our global notifier.
    // When notified, it will call the _refreshMatches method.
    matchDataNotifier.addListener(_refreshMatches);
    // Fetch the initial set of matches when the widget is first created
    _refreshMatches();
  }

  @override
  void dispose() {
    // It's important to remove the listener when the widget is destroyed
    // to prevent memory leaks.
    matchDataNotifier.removeListener(_refreshMatches);
    super.dispose();
  }

  // A helper method to refresh the list by re-fetching data from the service.
  void _refreshMatches() {
    // We check if the widget is still part of the widget tree ("mounted")
    // before calling setState to avoid errors.
    if (mounted) {
      setState(() {
        _upcomingMatchesFuture = DatabaseService.getMatches();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // The main widget structure remains the same, but it will now
    // automatically rebuild with fresh data when _refreshMatches is called.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 8.0, bottom: 12.0),
          child: Text(
            "Upcoming Key Matches",
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              shadows: [Shadow(color: Colors.black54, blurRadius: 4, offset: Offset(1, 1))],
            ),
          ),
        ),
        // Use a FutureBuilder to handle the data loading states
        SizedBox(
          height: 160,
          child: FutureBuilder<List<Match>>(
            future: _upcomingMatchesFuture,
            builder: (context, snapshot) {
              // Show a loading indicator while data is being fetched
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator(color: Colors.white));
              }

              // Show an error message if something went wrong
              if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}', style: const TextStyle(color: Colors.white)));
              }

              // Show a message if no matches are scheduled
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(
                  child: Text(
                    'No matches scheduled yet.',
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                );
              }

              // If data is available, display the list of matches
              final upcomingMatches = snapshot.data!;
              return ListView.builder(
                scrollDirection: Axis.horizontal,
                // Show a maximum of 5 key matches, or fewer if not available
                itemCount: upcomingMatches.length > 5 ? 5 : upcomingMatches.length,
                itemBuilder: (context, index) {
                  final match = upcomingMatches[index];
                  return _buildMatchCard(context, match);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  /// Builds the individual card for each match.
  Widget _buildMatchCard(BuildContext context, Match match) {
    return Container(
      width: 300,
      margin: const EdgeInsets.symmetric(horizontal: 8.0),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.5),
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Match Title (e.g., Round of 32)
            Text(
              match.round,
              style: const TextStyle(
                color: Colors.greenAccent,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            // Players
            _playerInfo(name: match.player1Name),
            const SizedBox(height: 4),
            _playerInfo(name: match.player2Name),
            const SizedBox(height: 8),
            // Match Info Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Court: ${match.court}",
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
                Text(
                  // Format the time
                  DateFormat('h:mm a').format(match.matchTime),
                  style: const TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// A small helper widget for displaying a player's name.
  Widget _playerInfo({required String name}) {
    return Text(
      name,
      style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
      overflow: TextOverflow.ellipsis,
    );
  }
}
