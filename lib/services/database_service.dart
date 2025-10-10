// lib/services/database_service.dart
// This file SIMULATES a database using in-memory lists.

import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/player_model.dart';
import '../models/court_model.dart';
import '../models/match_model.dart' as app;
import 'match_notifier.dart';

class DatabaseService {
  // --- MOCK DATABASE TABLES ---
  static final List<Player> _players = [];
  static final List<Court> _courts = [];
  static final List<app.Match> _matches = [];
  static int _playerAutoIncrementId = 1;
  static int _courtAutoIncrementId = 1;
  static int _matchAutoIncrementId = 1;

  // --- Player Methods ---
  static Future<void> addPlayer(Player player) async {
    await Future.delayed(const Duration(milliseconds: 50));
    final newPlayer = Player(
      id: _playerAutoIncrementId++,
      name: player.name,
      seed: player.seed,
    );
    _players.add(newPlayer);
  }

  static Future<List<Player>> getPlayers() async {
    await Future.delayed(const Duration(milliseconds: 50));
    _players.sort((a, b) => a.seed.compareTo(b.seed));
    return List.from(_players);
  }

  static Future<Player?> getPlayerById(int id) async {
    await Future.delayed(const Duration(milliseconds: 20));
    try {
      return _players.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }

  static Future<void> updatePlayer(Player updatedPlayer) async {
    await Future.delayed(const Duration(milliseconds: 50));
    final index = _players.indexWhere((p) => p.id == updatedPlayer.id);
    if (index != -1) {
      _players[index] = updatedPlayer;
    }
  }

  static Future<void> deletePlayer(int id) async {
    await Future.delayed(const Duration(milliseconds: 50));
    _players.removeWhere((p) => p.id == id);
  }

  // --- Court Methods ---
  static Future<void> addCourt(Court court) async {
    await Future.delayed(const Duration(milliseconds: 50));
    final newCourt = Court(
      id: _courtAutoIncrementId++,
      name: court.name,
      venue: court.venue,
    );
    _courts.add(newCourt);
  }

  static Future<List<Court>> getCourts() async {
    await Future.delayed(const Duration(milliseconds: 50));
    return List.from(_courts);
  }

  static Future<void> updateCourt(Court updatedCourt) async {
    await Future.delayed(const Duration(milliseconds: 50));
    final index = _courts.indexWhere((c) => c.id == updatedCourt.id);
    if (index != -1) {
      _courts[index] = updatedCourt;
    }
  }

  static Future<void> deleteCourt(int id) async {
    await Future.delayed(const Duration(milliseconds: 50));
    _courts.removeWhere((c) => c.id == id);
  }

  // --- Bracket & Match Methods ---
  static Future<void> generateAndSaveDraw(List<Player> players, List<Court> courts) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _matches.clear();
    _matchAutoIncrementId = 1;

    if (players.length < 2 || courts.isEmpty) {
      notifyMatchDataChanged();
      return;
    }

    final random = Random();
    players.shuffle(random);

    DateTime matchTime = DateTime.now().add(const Duration(hours: 1));
    int courtIndex = 0;
    int matchesInRound = players.length ~/ 2;
    final roundName = 'Round of ${players.length}';

    for (int i = 0; i < matchesInRound; i++) {
      final player1 = players[i * 2];
      final player2 = players[i * 2 + 1];

      final match = app.Match(
        id: _matchAutoIncrementId++,
        player1Id: player1.id!,
        player2Id: player2.id!,
        player1Name: player1.name,
        player2Name: player2.name,
        round: roundName,
        court: courts[courtIndex % courts.length].name,
        matchTime: matchTime,
      );
      _matches.add(match);
      matchTime = matchTime.add(const Duration(minutes: 90));
      courtIndex++;
    }

    notifyMatchDataChanged();
  }

  static Future<List<app.Match>> getMatches() async {
    await Future.delayed(const Duration(milliseconds: 100));
    _matches.sort((a, b) => a.id!.compareTo(b.id!));
    return List.from(_matches);
  }

  /// Updates a match with a winner and score, then creates the next-round match if ready.
  static Future<void> updateMatchResult({
    required int matchId,
    required int winnerId,
    required String score,
  }) async {
    await Future.delayed(const Duration(milliseconds: 100));

    final matchIndex = _matches.indexWhere((m) => m.id == matchId);
    if (matchIndex == -1) return;

    // 1. Update the current match using the corrected copyWith syntax
    // --- FIX IS HERE ---
    _matches[matchIndex] = _matches[matchIndex].copyWith(
      winnerId: () => winnerId,
      score: () => score,
    );
    // --- END OF FIX ---

    final currentMatch = _matches[matchIndex];

    // 2. Logic to create the next round's match
    final roundMatches = _matches.where((m) => m.round == currentMatch.round).toList();
    final matchIndexInRound = roundMatches.indexWhere((m) => m.id == currentMatch.id);

    int pairedMatchIndex = (matchIndexInRound.isEven) ? matchIndexInRound + 1 : matchIndexInRound - 1;

    if (pairedMatchIndex >= 0 && pairedMatchIndex < roundMatches.length) {
      final pairedMatch = roundMatches[pairedMatchIndex];
      if (pairedMatch.winnerId != null) {
        final winnerOfCurrentMatch = await getPlayerById(winnerId);
        final winnerOfPairedMatch = await getPlayerById(pairedMatch.winnerId!);

        if (winnerOfCurrentMatch != null && winnerOfPairedMatch != null) {
          final nextRoundName = getNextRoundName(currentMatch.round);
          if (nextRoundName != 'Champion') {
            await _createOrUpdateNextRoundMatch(winnerOfCurrentMatch, winnerOfPairedMatch, nextRoundName);
          }
        }
      }
    }
    notifyMatchDataChanged();
  }

  static Future<void> resetBracket() async {
    await Future.delayed(const Duration(milliseconds: 100));
    if (_matches.isEmpty) return;

    final firstRoundName = _matches.first.round;
    _matches.removeWhere((m) => m.round != firstRoundName);

    // Reset the remaining first-round matches using the corrected copyWith syntax
    for (int i = 0; i < _matches.length; i++) {
      // --- FIX IS HERE ---
      _matches[i] = _matches[i].copyWith(
        winnerId: () => null,
        score: () => null,
      );
      // --- END OF FIX ---
    }

    notifyMatchDataChanged();
  }

  // --- Helper Methods ---
  static String getNextRoundName(String currentRoundName) {
    if (currentRoundName.contains('Final')) return 'Champion';
    final int currentSize = int.tryParse(currentRoundName.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    if (currentSize <= 2) return 'Final';
    if (currentSize <= 4) return 'Semi-final';
    if (currentSize <= 8) return 'Quarter-final';
    return 'Round of ${currentSize ~/ 2}';
  }

  static Future<void> _createOrUpdateNextRoundMatch(Player player1, Player player2, String roundName) async {
    final courts = await getCourts();
    final courtName = courts.isNotEmpty ? courts.first.name : 'TBD';

    final exists = _matches.any((m) =>
    m.round == roundName &&
        ((m.player1Id == player1.id && m.player2Id == player2.id) ||
            (m.player1Id == player2.id && m.player2Id == player1.id)));

    if (!exists) {
      final newMatch = app.Match(
        id: _matchAutoIncrementId++,
        player1Id: player1.id!,
        player2Id: player2.id!,
        player1Name: player1.name,
        player2Name: player2.name,
        round: roundName,
        court: courtName,
        matchTime: DateTime.now().add(const Duration(days: 1)),
      );
      _matches.add(newMatch);
    }
  }
}
