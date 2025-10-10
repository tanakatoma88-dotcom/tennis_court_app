// lib/models/match_model.dart
import 'package:flutter/material.dart';

class Match {
  final int? id;
  final int player1Id;
  final int player2Id;
  final String player1Name;final String player2Name;
  final String round;
  final String court;
  final DateTime matchTime;
  final int? winnerId;
  final String? score;

  Match({
    this.id,
    required this.player1Id,
    required this.player2Id,
    required this.player1Name,
    required this.player2Name,
    required this.round,
    required this.court,
    required this.matchTime,
    this.winnerId,
    this.score,
  });

  // --- FIX STARTS HERE: Add the copyWith method ---
  Match copyWith({
    int? id,
    int? player1Id,
    int? player2Id,
    String? player1Name,
    String? player2Name,
    String? round,
    String? court,
    DateTime? matchTime,
    ValueGetter<int?>? winnerId, // Use ValueGetter to allow setting null
    ValueGetter<String?>? score,   // Use ValueGetter to allow setting null
  }) {
    return Match(
      id: id ?? this.id,
      player1Id: player1Id ?? this.player1Id,
      player2Id: player2Id ?? this.player2Id,
      player1Name: player1Name ?? this.player1Name,
      player2Name: player2Name ?? this.player2Name,
      round: round ?? this.round,
      court: court ?? this.court,
      matchTime: matchTime ?? this.matchTime,
      winnerId: winnerId != null ? winnerId() : this.winnerId,
      score: score != null ? score() : this.score,
    );
  }
  // --- FIX ENDS HERE ---

  // For database mapping
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'player1Id': player1Id,
      'player2Id': player2Id,
      'player1Name': player1Name,
      'player2Name': player2Name,
      'round': round,
      'court': court,
      'matchTime': matchTime.toIso8601String(), // Store as text
      'winnerId': winnerId,
      'score': score,
    };
  }

  // From database map
  static Match fromMap(Map<String, dynamic> map) {
    return Match(
      id: map['id'],
      player1Id: map['player1Id'],
      player2Id: map['player2Id'],
      player1Name: map['player1Name'],
      player2Name: map['player2Name'],
      round: map['round'],
      court: map['court'],
      matchTime: DateTime.parse(map['matchTime']), // Parse from text
      winnerId: map['winnerId'],
      score: map['score'],
    );
  }
}
