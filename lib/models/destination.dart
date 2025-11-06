class Destination {
  final String id;
  final String name;
  final String location;
  final List<String> images;
  final String description;
  final String fullDescription;
  final List<String> highlights;
  final String duration;
  final String price;
  final double rating;
  final bool isActive;
  final int createdAt;
  final int updatedAt;

  Destination({
    required this.id,
    required this.name,
    required this.location,
    required this.images,
    required this.description,
    required this.fullDescription,
    required this.highlights,
    required this.duration,
    required this.price,
    required this.rating,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Destination.fromMap(Map<String, dynamic> map, String id) {
    // Handle both old single image format and new multiple images format
    List<String> images = [];
    if (map['images'] != null) {
      images = List<String>.from(map['images']);
    } else if (map['image'] != null && map['image'].toString().isNotEmpty) {
      // Backward compatibility: convert single image to list
      images = [map['image'].toString()];
    }
    
    return Destination(
      id: id,
      name: map['name'] ?? '',
      location: map['location'] ?? '',
      images: images,
      description: map['description'] ?? '',
      fullDescription: map['fullDescription'] ?? '',
      highlights: List<String>.from(map['highlights'] ?? []),
      duration: map['duration'] ?? '',
      price: map['price'] ?? '',
      rating: (map['rating'] ?? 0).toDouble(),
      isActive: map['isActive'] ?? true,
      createdAt: map['createdAt'] ?? DateTime.now().millisecondsSinceEpoch,
      updatedAt: map['updatedAt'] ?? DateTime.now().millisecondsSinceEpoch,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'location': location,
      'images': images,
      'description': description,
      'fullDescription': fullDescription,
      'highlights': highlights,
      'duration': duration,
      'price': price,
      'rating': rating,
      'isActive': isActive,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  Destination copyWith({
    String? id,
    String? name,
    String? location,
    List<String>? images,
    String? description,
    String? fullDescription,
    List<String>? highlights,
    String? duration,
    String? price,
    double? rating,
    bool? isActive,
    int? createdAt,
    int? updatedAt,
  }) {
    return Destination(
      id: id ?? this.id,
      name: name ?? this.name,
      location: location ?? this.location,
      images: images ?? this.images,
      description: description ?? this.description,
      fullDescription: fullDescription ?? this.fullDescription,
      highlights: highlights ?? this.highlights,
      duration: duration ?? this.duration,
      price: price ?? this.price,
      rating: rating ?? this.rating,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
