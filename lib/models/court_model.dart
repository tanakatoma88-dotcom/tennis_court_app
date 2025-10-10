// lib/models/court_model.dart

class Court {
  final int? id;
  final String name;
  final String venue;

  Court({
    this.id,
    required this.name,
    required this.venue,});

  // --- FIX: ADD THESE METHODS ---

  // Factory constructor to create a Court from a map
  factory Court.fromMap(Map<String, dynamic> map) {
    return Court(
      id: map['id'],
      name: map['name'],
      venue: map['venue'],
    );
  }

  // Method to convert a Court object to a map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'venue': venue,
    };
  }
}
