class Player {
  final int seed;
  final String name;

  Player({
    required this.seed,
    required this.name,
  });

  Map<String, dynamic> toJson() {
    return {
      'seed': seed,
      'name': name,
    };
  }

  factory Player.fromJson(Map<String, dynamic> json) {
    return Player(
      seed: json['seed'],
      name: json['name'],
    );
  }
}