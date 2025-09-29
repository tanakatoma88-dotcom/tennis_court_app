class Match {
  final String court;
  final String time;
  final String players;
  final String round;

  Match({
    required this.court,
    required this.time,
    required this.players,
    required this.round,
  });

  Map<String, dynamic> toJson() {
    return {
      'court': court,
      'time': time,
      'players': players,
      'round': round,
    };
  }

  factory Match.fromJson(Map<String, dynamic> json) {
    return Match(
      court: json['court'],
      time: json['time'],
      players: json['players'],
      round: json['round'],
    );
  }
}
