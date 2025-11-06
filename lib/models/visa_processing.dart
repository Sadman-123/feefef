class VisaProcessing {
  final String? id;
  final String thumbnailUrl;
  final String visaName;
  final List<String> requirements;
  final double price;
  final String visaType;
  final DateTime createdAt;
  final DateTime updatedAt;

  VisaProcessing({
    this.id,
    required this.thumbnailUrl,
    required this.visaName,
    required this.requirements,
    required this.price,
    required this.visaType,
    required this.createdAt,
    required this.updatedAt,
  });

  // Convert VisaProcessing to Map for Firebase Realtime Database
  Map<String, dynamic> toMap() {
    return {
      'thumbnailUrl': thumbnailUrl,
      'visaName': visaName,
      'requirements': requirements,
      'price': price,
      'visaType': visaType,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // Create VisaProcessing from Map (from Firebase Realtime Database)
  factory VisaProcessing.fromMap(Map<String, dynamic> map, String id) {
    // Handle both old format (single string) and new format (array)
    List<String> requirementsList = [];
    
    // Check for new 'requirements' field first
    if (map['requirements'] != null) {
      if (map['requirements'] is List) {
        requirementsList = List<String>.from(map['requirements']);
      } else if (map['requirements'] is String) {
        // Legacy support: convert single string to array
        requirementsList = [map['requirements']];
      }
    }
    // Fallback to old 'visaRules' field for backward compatibility
    else if (map['visaRules'] != null) {
      if (map['visaRules'] is String && map['visaRules'].toString().trim().isNotEmpty) {
        requirementsList = [map['visaRules']];
      }
    }
    
    
    return VisaProcessing(
      id: id,
      thumbnailUrl: map['thumbnailUrl'] ?? '',
      visaName: map['visaName'] ?? '',
      requirements: requirementsList,
      price: (map['price'] ?? 0.0).toDouble(),
      visaType: map['visaType'] ?? '',
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
    );
  }

  // Create a copy of VisaProcessing with updated fields
  VisaProcessing copyWith({
    String? id,
    String? thumbnailUrl,
    String? visaName,
    List<String>? requirements,
    double? price,
    String? visaType,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return VisaProcessing(
      id: id ?? this.id,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      visaName: visaName ?? this.visaName,
      requirements: requirements ?? this.requirements,
      price: price ?? this.price,
      visaType: visaType ?? this.visaType,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}


