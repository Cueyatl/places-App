class TrackPoint {
  final int? id;
  final String name;
  final String description;
  final double latitude;
  final double longitude;
  final int score; // 1 to 5
  final DateTime createdAt;

  TrackPoint({
    this.id,
    required this.name,
    this.description = '',
    required this.latitude,
    required this.longitude,
    required this.score,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  // Convert TrackPoint to Map for database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'latitude': latitude,
      'longitude': longitude,
      'score': score,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // Create TrackPoint from Map
  factory TrackPoint.fromMap(Map<String, dynamic> map) {
    return TrackPoint(
      id: map['id'] as int?,
      name: map['name'] as String,
      description: map['description'] as String,
      latitude: map['latitude'] as double,
      longitude: map['longitude'] as double,
      score: map['score'] as int,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  // Copy with method for updates
  TrackPoint copyWith({
    int? id,
    String? name,
    String? description,
    double? latitude,
    double? longitude,
    int? score,
    DateTime? createdAt,
  }) {
    return TrackPoint(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      score: score ?? this.score,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() {
    return 'TrackPoint{id: $id, name: $name, description: $description, lat: $latitude, lng: $longitude, score: $score, createdAt: $createdAt}';
  }
}
