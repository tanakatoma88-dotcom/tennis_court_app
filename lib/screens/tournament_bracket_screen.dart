// lib/screens/tournament_bracket_screen.dart
import 'package:flutter/material.dart';
import 'package:tennis_court_app/models/match_model.dart' as app;
import 'package:tennis_court_app/services/database_service.dart';
import 'package:tennis_court_app/services/match_notifier.dart';
import 'package:tennis_court_app/widgets/bracket_match_card.dart';
import 'package:tennis_court_app/widgets/connector_line.dart';
import 'dart:math';

class TournamentBracketScreen extends StatefulWidget {
  const TournamentBracketScreen({super.key});

  @override
  State<TournamentBracketScreen> createState() => _TournamentBracketScreenState();
}

class _TournamentBracketScreenState extends State<TournamentBracketScreen> {
  late Future<List<app.Match>> _matchesFuture;

  @override
  void initState() {
    super.initState();
    matchDataNotifier.addListener(_refreshMatches);
    _refreshMatches();
  }

  @override
  void dispose() {
    matchDataNotifier.removeListener(_refreshMatches);
    super.dispose();
  }

  void _refreshMatches() {
    if (mounted) {
      setState(() {
        _matchesFuture = DatabaseService.getMatches();
      });
    }
  }

  Future<void> _resetBracket() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Bracket?'),
        content: const Text('This will clear all results and rounds after the first. This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await DatabaseService.resetBracket();
    }
  }

  Future<void> _showSetResultDialog(app.Match match) async {
    if (match.player1Name == 'TBD' || match.player2Name == 'TBD') return;

    final scoreController = TextEditingController(text: match.score ?? '');
    int? selectedWinnerId = match.winnerId;
    final bool isEditing = match.winnerId != null;

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(isEditing ? 'Edit Match Result' : 'Set Match Result'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<int>(
                    value: selectedWinnerId,
                    items: [
                      DropdownMenuItem(value: match.player1Id, child: Text(match.player1Name)),
                      DropdownMenuItem(value: match.player2Id, child: Text(match.player2Name)),
                    ],
                    onChanged: (value) => setState(() => selectedWinnerId = value),
                    decoration: const InputDecoration(labelText: 'Winner'),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: scoreController,
                    decoration: const InputDecoration(labelText: 'Score (e.g., 6-4, 6-3)'),
                  ),
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
                FilledButton(
                  onPressed: () {
                    if (selectedWinnerId != null && scoreController.text.isNotEmpty) {
                      Navigator.of(context).pop({'winnerId': selectedWinnerId, 'score': scoreController.text});
                    }
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result != null) {
      await DatabaseService.updateMatchResult(
        matchId: match.id!,
        winnerId: result['winnerId'],
        score: result['score'],
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // --- FIX: Make AppBar transparent to show background ---
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: const Text('Tournament Bracket'),
        // Make AppBar transparent as well
        backgroundColor: Colors.black.withOpacity(0.3),
        elevation: 0,
      ),
      // --- FIX: Wrap body in a Container with a background image ---
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/images/back11.jpg"), // Using your existing background
            fit: BoxFit.cover,
          ),
        ),
        child: FutureBuilder<List<app.Match>>(
          future: _matchesFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator(color: Colors.white));
            }
            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}', style: const TextStyle(color: Colors.white)));
            }
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text('No draw has been generated yet.', style: TextStyle(color: Colors.white70)));
            }

            final matchesByRound = _groupMatchesByRound(snapshot.data!);

            return InteractiveViewer(
              constrained: false,
              minScale: 0.2,
              maxScale: 2.0,
              child: Padding(
                padding: const EdgeInsets.all(32.0),
                child: _buildBracket(matchesByRound),
              ),
            );
          },
        ),
      ),
    );
  }

  Map<String, List<app.Match>> _groupMatchesByRound(List<app.Match> matches) {
    final Map<String, List<app.Match>> grouped = {};
    for (var match in matches) {
      (grouped[match.round] ??= []).add(match);
    }
    final sortedKeys = grouped.keys.toList()
      ..sort((a, b) => _roundValue(b).compareTo(_roundValue(a)));
    return {for (var key in sortedKeys) key: grouped[key]!};
  }

  int _roundValue(String roundName) {
    if (roundName.startsWith('Round of')) return int.parse(roundName.split(' ').last);
    const order = {'Quarter-final': 8, 'Semi-final': 4, 'Final': 2, 'Champion': 1};
    return order[roundName] ?? 0;
  }

  Widget _buildBracket(Map<String, List<app.Match>> matchesByRound) {
    final roundKeys = matchesByRound.keys.toList();
    if (roundKeys.isEmpty) return const SizedBox.shrink();

    List<Widget> roundWidgets = [];
    for (var i = 0; i < roundKeys.length; i++) {
      final roundName = roundKeys[i];
      final roundMatches = matchesByRound[roundName]!;
      roundWidgets.add(_buildRoundColumn(roundMatches, isFirstRound: i == 0));
    }

    final finalRoundName = roundKeys.last;
    if (finalRoundName == 'Final' && matchesByRound[finalRoundName]![0].winnerId != null) {
      final finalMatch = matchesByRound[finalRoundName]![0];
      roundWidgets.add(
        Padding(
          padding: const EdgeInsets.only(left: 40.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              BracketMatchCard(match: finalMatch, isWinner: true),
            ],
          ),
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: roundWidgets,
    );
  }

  Widget _buildRoundColumn(List<app.Match> matches, {bool isFirstRound = false}) {
    const double pairSpacing = 30.0;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: isFirstRound ? 0 : 40.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(matches.length, (index) {
          final match = matches[index];
          final isBottomInPair = index % 2 != 0;
          return Padding(
            padding: EdgeInsets.only(bottom: isBottomInPair ? pairSpacing : 0),
            child: _buildMatchWithConnector(match, isTop: !isBottomInPair),
          );
        }),
      ),
    );
  }

  Widget _buildMatchWithConnector(app.Match match, {required bool isTop}) {
    return Row(
      children: [
        BracketMatchCard(
          match: match,
          onTap: () => _showSetResultDialog(match),
        ),
        ConnectorLine(
          height: 100,
          width: 40,
          isTop: isTop,
        ),
      ],
    );
  }
}
