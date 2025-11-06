class CompanyInfo {
  final String? id;
  final String logoUrl;
  final String about;
  final String privacyPolicy;
  final String address;
  final DateTime createdAt;
  final DateTime updatedAt;

  CompanyInfo({
    this.id,
    required this.logoUrl,
    required this.about,
    required this.privacyPolicy,
    required this.address,
    required this.createdAt,
    required this.updatedAt,
  });

  // Convert CompanyInfo to Map for Firebase Realtime Database
  Map<String, dynamic> toMap() {
    return {
      'logoUrl': logoUrl,
      'about': about,
      'privacyPolicy': privacyPolicy,
      'address': address,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // Create CompanyInfo from Map (from Firebase Realtime Database)
  factory CompanyInfo.fromMap(Map<String, dynamic> map, String id) {
    return CompanyInfo(
      id: id,
      logoUrl: map['logoUrl'] ?? '',
      about: map['about'] ?? '',
      privacyPolicy: map['privacyPolicy'] ?? '',
      address: map['address'] ?? '',
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
    );
  }

  // Create a copy of CompanyInfo with updated fields
  CompanyInfo copyWith({
    String? id,
    String? logoUrl,
    String? about,
    String? privacyPolicy,
    String? address,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return CompanyInfo(
      id: id ?? this.id,
      logoUrl: logoUrl ?? this.logoUrl,
      about: about ?? this.about,
      privacyPolicy: privacyPolicy ?? this.privacyPolicy,
      address: address ?? this.address,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}


