class TravelPost {
  final String? id;
  final String title;
  final String description;
  final String location;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? imageUrl;
  final double? rating;
  final List<String> tags;

  TravelPost({
    this.id,
    required this.title,
    required this.description,
    required this.location,
    required this.createdAt,
    required this.updatedAt,
    this.imageUrl,
    this.rating,
    this.tags = const [],
  });

  // Convert TravelPost to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'location': location,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'imageUrl': imageUrl,
      'rating': rating,
      'tags': tags,
    };
  }

  // Create TravelPost from Map (from Firestore)
  factory TravelPost.fromMap(Map<String, dynamic> map, String id) {
    return TravelPost(
      id: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      location: map['location'] ?? '',
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
      imageUrl: map['imageUrl'],
      rating: map['rating']?.toDouble(),
      tags: List<String>.from(map['tags'] ?? []),
    );
  }

  // Create a copy of TravelPost with updated fields
  TravelPost copyWith({
    String? id,
    String? title,
    String? description,
    String? location,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? imageUrl,
    double? rating,
    List<String>? tags,
  }) {
    return TravelPost(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      location: location ?? this.location,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      imageUrl: imageUrl ?? this.imageUrl,
      rating: rating ?? this.rating,
      tags: tags ?? this.tags,
    );
  }
}


