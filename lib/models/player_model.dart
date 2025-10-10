// lib/models/player_model.dart

class Player {
  final int? id;
  final String name;
  final int seed;

  Player({
    this.id,
    required this.name,
    required this.seed,
  });

  // --- FIX: ADD THESE METHODS ---

  // Factory constructor to create a Player from a map (e.g., from the database)
  factory Player.fromMap(Map<String, dynamic> map) {
    return Player(
      id: map['id'],
      name: map['name'],
      seed: map['seed'],
    );
  }

  // Method to convert a Player object to a map (e.g., for inserting into the database)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'seed': seed,
    };
  }
}
