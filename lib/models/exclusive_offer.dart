class ExclusiveOffer {
  final String id;
  final String type; // 'tour' or 'visa'
  final String title;
  final String image;
  final double price;
  final String location;
  final String duration;
  final String? description;
  final bool isActive;
  final int createdAt;
  final int updatedAt;

  ExclusiveOffer({
    required this.id,
    required this.type,
    required this.title,
    required this.image,
    required this.price,
    required this.location,
    required this.duration,
    this.description,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ExclusiveOffer.fromMap(Map<String, dynamic> map, String id) {
    return ExclusiveOffer(
      id: id,
      type: map['type'] ?? 'tour',
      title: map['title'] ?? '',
      image: map['image'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      location: map['location'] ?? '',
      duration: map['duration'] ?? '',
      description: map['description'],
      isActive: map['isActive'] ?? true,
      createdAt: map['createdAt'] ?? DateTime.now().millisecondsSinceEpoch,
      updatedAt: map['updatedAt'] ?? DateTime.now().millisecondsSinceEpoch,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'type': type,
      'title': title,
      'image': image,
      'price': price,
      'location': location,
      'duration': duration,
      'description': description,
      'isActive': isActive,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  ExclusiveOffer copyWith({
    String? id,
    String? type,
    String? title,
    String? image,
    double? price,
    String? location,
    String? duration,
    String? description,
    bool? isActive,
    int? createdAt,
    int? updatedAt,
  }) {
    return ExclusiveOffer(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      image: image ?? this.image,
      price: price ?? this.price,
      location: location ?? this.location,
      duration: duration ?? this.duration,
      description: description ?? this.description,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
