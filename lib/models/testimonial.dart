class Testimonial {
  final String id;
  final String name;
  final String location;
  final double rating;
  final String text;
  final String image;
  final String trip;
  final bool isActive;
  final int createdAt;
  final int updatedAt;

  Testimonial({
    required this.id,
    required this.name,
    required this.location,
    required this.rating,
    required this.text,
    required this.image,
    required this.trip,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Testimonial.fromMap(Map<String, dynamic> map, String id) {
    return Testimonial(
      id: id,
      name: map['name'] ?? '',
      location: map['location'] ?? '',
      rating: (map['rating'] ?? 0).toDouble(),
      text: map['text'] ?? '',
      image: map['image'] ?? '',
      trip: map['trip'] ?? '',
      isActive: map['isActive'] ?? true,
      createdAt: map['createdAt'] ?? DateTime.now().millisecondsSinceEpoch,
      updatedAt: map['updatedAt'] ?? DateTime.now().millisecondsSinceEpoch,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'location': location,
      'rating': rating,
      'text': text,
      'image': image,
      'trip': trip,
      'isActive': isActive,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  Testimonial copyWith({
    String? id,
    String? name,
    String? location,
    double? rating,
    String? text,
    String? image,
    String? trip,
    bool? isActive,
    int? createdAt,
    int? updatedAt,
  }) {
    return Testimonial(
      id: id ?? this.id,
      name: name ?? this.name,
      location: location ?? this.location,
      rating: rating ?? this.rating,
      text: text ?? this.text,
      image: image ?? this.image,
      trip: trip ?? this.trip,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
