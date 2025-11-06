class VisaPackage {
  final String id;
  final String visaName;
  final String visaType;
  final double price;
  final String image;
  final String processingTime;
  final List<String> requirements;
  final Map<String, List<String>> categorizedRequirements;
  final String description;
  final bool isActive;
  final int createdAt;
  final int updatedAt;

  VisaPackage({
    required this.id,
    required this.visaName,
    required this.visaType,
    required this.price,
    required this.image,
    required this.processingTime,
    required this.requirements,
    this.categorizedRequirements = const {},
    required this.description,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });

  factory VisaPackage.fromMap(Map<String, dynamic> map, String id) {
    // Handle categorized requirements
    Map<String, List<String>> categorizedReqs = {};
    if (map['categorizedRequirements'] != null) {
      final Map<String, dynamic> catReqs = Map<String, dynamic>.from(map['categorizedRequirements']);
      catReqs.forEach((key, value) {
        if (value is List) {
          categorizedReqs[key] = List<String>.from(value);
        }
      });
    }
    
    return VisaPackage(
      id: id,
      visaName: map['visaName'] ?? '',
      visaType: map['visaType'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      image: map['image'] ?? '',
      processingTime: map['processingTime'] ?? '',
      requirements: List<String>.from(map['requirements'] ?? []),
      categorizedRequirements: categorizedReqs,
      description: map['description'] ?? '',
      isActive: map['isActive'] ?? true,
      createdAt: map['createdAt'] ?? DateTime.now().millisecondsSinceEpoch,
      updatedAt: map['updatedAt'] ?? DateTime.now().millisecondsSinceEpoch,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'visaName': visaName,
      'visaType': visaType,
      'price': price,
      'image': image,
      'processingTime': processingTime,
      'requirements': requirements,
      'categorizedRequirements': categorizedRequirements,
      'description': description,
      'isActive': isActive,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  VisaPackage copyWith({
    String? id,
    String? visaName,
    String? visaType,
    double? price,
    String? image,
    String? processingTime,
    List<String>? requirements,
    Map<String, List<String>>? categorizedRequirements,
    String? description,
    bool? isActive,
    int? createdAt,
    int? updatedAt,
  }) {
    return VisaPackage(
      id: id ?? this.id,
      visaName: visaName ?? this.visaName,
      visaType: visaType ?? this.visaType,
      price: price ?? this.price,
      image: image ?? this.image,
      processingTime: processingTime ?? this.processingTime,
      requirements: requirements ?? this.requirements,
      categorizedRequirements: categorizedRequirements ?? this.categorizedRequirements,
      description: description ?? this.description,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
