import 'package:firebase_database/firebase_database.dart';
import '../models/visa_package.dart';
import '../models/exclusive_offer.dart';
import '../models/destination.dart';
import '../models/testimonial.dart';

class CrudService {
  static final FirebaseDatabase _database = FirebaseDatabase.instance;

  // ==================== VISA PACKAGES ====================
  
  static const String _visaPackagesCollection = 'visa_packages';
  
  // Create visa package
  static Future<String> createVisaPackage(VisaPackage visaPackage) async {
    try {
      final ref = _database.ref(_visaPackagesCollection);
      final newRef = ref.push();
      final now = DateTime.now().millisecondsSinceEpoch;
      
      final data = visaPackage.copyWith(
        id: newRef.key!,
        createdAt: now,
        updatedAt: now,
      ).toMap();
      
      await newRef.set(data);
      return newRef.key!;
    } catch (e) {
      throw Exception('Failed to create visa package: $e');
    }
  }

  // Read all visa packages
  static Stream<List<VisaPackage>> getVisaPackages() {
    return _database.ref(_visaPackagesCollection).onValue.map((event) {
      if (event.snapshot.value == null) {
        return <VisaPackage>[];
      }
      
      final Map<dynamic, dynamic> data = event.snapshot.value as Map<dynamic, dynamic>;
      final List<VisaPackage> packages = [];
      
      data.forEach((key, value) {
        if (value is Map<dynamic, dynamic>) {
          packages.add(VisaPackage.fromMap(Map<String, dynamic>.from(value), key));
        }
      });
      
      // Sort by createdAt descending
      packages.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return packages;
    });
  }

  // Read single visa package
  static Future<VisaPackage?> getVisaPackage(String id) async {
    try {
      final snapshot = await _database.ref('$_visaPackagesCollection/$id').get();
      if (snapshot.exists) {
        final data = snapshot.value as Map<dynamic, dynamic>;
        return VisaPackage.fromMap(Map<String, dynamic>.from(data), id);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get visa package: $e');
    }
  }

  // Update visa package
  static Future<void> updateVisaPackage(String id, VisaPackage visaPackage) async {
    try {
      final now = DateTime.now().millisecondsSinceEpoch;
      final data = visaPackage.copyWith(
        id: id,
        updatedAt: now,
      ).toMap();
      
      await _database.ref('$_visaPackagesCollection/$id').update(data);
    } catch (e) {
      throw Exception('Failed to update visa package: $e');
    }
  }

  // Delete visa package
  static Future<void> deleteVisaPackage(String id) async {
    try {
      await _database.ref('$_visaPackagesCollection/$id').remove();
    } catch (e) {
      throw Exception('Failed to delete visa package: $e');
    }
  }

  // ==================== EXCLUSIVE OFFERS ====================
  
  static const String _exclusiveOffersCollection = 'exclusive_offers';
  
  // Create exclusive offer
  static Future<String> createExclusiveOffer(ExclusiveOffer offer) async {
    try {
      final ref = _database.ref(_exclusiveOffersCollection);
      final newRef = ref.push();
      final now = DateTime.now().millisecondsSinceEpoch;
      
      final data = offer.copyWith(
        id: newRef.key!,
        createdAt: now,
        updatedAt: now,
      ).toMap();
      
      await newRef.set(data);
      return newRef.key!;
    } catch (e) {
      throw Exception('Failed to create exclusive offer: $e');
    }
  }

  // Read all exclusive offers
  static Stream<List<ExclusiveOffer>> getExclusiveOffers() {
    return _database.ref(_exclusiveOffersCollection).onValue.map((event) {
      if (event.snapshot.value == null) {
        return <ExclusiveOffer>[];
      }
      
      final Map<dynamic, dynamic> data = event.snapshot.value as Map<dynamic, dynamic>;
      final List<ExclusiveOffer> offers = [];
      
      data.forEach((key, value) {
        if (value is Map<dynamic, dynamic>) {
          offers.add(ExclusiveOffer.fromMap(Map<String, dynamic>.from(value), key));
        }
      });
      
      // Sort by createdAt descending
      offers.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return offers;
    });
  }

  // Read single exclusive offer
  static Future<ExclusiveOffer?> getExclusiveOffer(String id) async {
    try {
      final snapshot = await _database.ref('$_exclusiveOffersCollection/$id').get();
      if (snapshot.exists) {
        final data = snapshot.value as Map<dynamic, dynamic>;
        return ExclusiveOffer.fromMap(Map<String, dynamic>.from(data), id);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get exclusive offer: $e');
    }
  }

  // Update exclusive offer
  static Future<void> updateExclusiveOffer(String id, ExclusiveOffer offer) async {
    try {
      final now = DateTime.now().millisecondsSinceEpoch;
      final data = offer.copyWith(
        id: id,
        updatedAt: now,
      ).toMap();
      
      await _database.ref('$_exclusiveOffersCollection/$id').update(data);
    } catch (e) {
      throw Exception('Failed to update exclusive offer: $e');
    }
  }

  // Delete exclusive offer
  static Future<void> deleteExclusiveOffer(String id) async {
    try {
      await _database.ref('$_exclusiveOffersCollection/$id').remove();
    } catch (e) {
      throw Exception('Failed to delete exclusive offer: $e');
    }
  }

  // ==================== DESTINATIONS ====================
  
  static const String _destinationsCollection = 'destinations';
  
  // Create destination
  static Future<String> createDestination(Destination destination) async {
    try {
      final ref = _database.ref(_destinationsCollection);
      final newRef = ref.push();
      final now = DateTime.now().millisecondsSinceEpoch;
      
      final data = destination.copyWith(
        id: newRef.key!,
        createdAt: now,
        updatedAt: now,
      ).toMap();
      
      await newRef.set(data);
      return newRef.key!;
    } catch (e) {
      throw Exception('Failed to create destination: $e');
    }
  }

  // Read all destinations
  static Stream<List<Destination>> getDestinations() {
    return _database.ref(_destinationsCollection).onValue.map((event) {
      if (event.snapshot.value == null) {
        return <Destination>[];
      }
      
      final Map<dynamic, dynamic> data = event.snapshot.value as Map<dynamic, dynamic>;
      final List<Destination> destinations = [];
      
      data.forEach((key, value) {
        if (value is Map<dynamic, dynamic>) {
          destinations.add(Destination.fromMap(Map<String, dynamic>.from(value), key));
        }
      });
      
      // Sort by createdAt descending
      destinations.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return destinations;
    });
  }

  // Read single destination
  static Future<Destination?> getDestination(String id) async {
    try {
      final snapshot = await _database.ref('$_destinationsCollection/$id').get();
      if (snapshot.exists) {
        final data = snapshot.value as Map<dynamic, dynamic>;
        return Destination.fromMap(Map<String, dynamic>.from(data), id);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get destination: $e');
    }
  }

  // Update destination
  static Future<void> updateDestination(String id, Destination destination) async {
    try {
      final now = DateTime.now().millisecondsSinceEpoch;
      final data = destination.copyWith(
        id: id,
        updatedAt: now,
      ).toMap();
      
      await _database.ref('$_destinationsCollection/$id').update(data);
    } catch (e) {
      throw Exception('Failed to update destination: $e');
    }
  }

  // Delete destination
  static Future<void> deleteDestination(String id) async {
    try {
      await _database.ref('$_destinationsCollection/$id').remove();
    } catch (e) {
      throw Exception('Failed to delete destination: $e');
    }
  }

  // ==================== SEARCH AND FILTER METHODS ====================
  
  // Search visa packages by name
  static Stream<List<VisaPackage>> searchVisaPackages(String query) {
    return _database.ref(_visaPackagesCollection).onValue.map((event) {
      if (event.snapshot.value == null) {
        return <VisaPackage>[];
      }
      
      final Map<dynamic, dynamic> data = event.snapshot.value as Map<dynamic, dynamic>;
      final List<VisaPackage> packages = [];
      
      data.forEach((key, value) {
        if (value is Map<dynamic, dynamic>) {
          final package = VisaPackage.fromMap(Map<String, dynamic>.from(value), key);
          if (package.visaName.toLowerCase().contains(query.toLowerCase()) ||
              package.visaType.toLowerCase().contains(query.toLowerCase())) {
            packages.add(package);
          }
        }
      });
      
      packages.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return packages;
    });
  }

  // Search exclusive offers by title or location
  static Stream<List<ExclusiveOffer>> searchExclusiveOffers(String query) {
    return _database.ref(_exclusiveOffersCollection).onValue.map((event) {
      if (event.snapshot.value == null) {
        return <ExclusiveOffer>[];
      }
      
      final Map<dynamic, dynamic> data = event.snapshot.value as Map<dynamic, dynamic>;
      final List<ExclusiveOffer> offers = [];
      
      data.forEach((key, value) {
        if (value is Map<dynamic, dynamic>) {
          final offer = ExclusiveOffer.fromMap(Map<String, dynamic>.from(value), key);
          if (offer.title.toLowerCase().contains(query.toLowerCase()) ||
              offer.location.toLowerCase().contains(query.toLowerCase())) {
            offers.add(offer);
          }
        }
      });
      
      offers.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return offers;
    });
  }

  // Search destinations by name or location
  static Stream<List<Destination>> searchDestinations(String query) {
    return _database.ref(_destinationsCollection).onValue.map((event) {
      if (event.snapshot.value == null) {
        return <Destination>[];
      }
      
      final Map<dynamic, dynamic> data = event.snapshot.value as Map<dynamic, dynamic>;
      final List<Destination> destinations = [];
      
      data.forEach((key, value) {
        if (value is Map<dynamic, dynamic>) {
          final destination = Destination.fromMap(Map<String, dynamic>.from(value), key);
          if (destination.name.toLowerCase().contains(query.toLowerCase()) ||
              destination.location.toLowerCase().contains(query.toLowerCase())) {
            destinations.add(destination);
          }
        }
      });
      
      destinations.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return destinations;
    });
  }

  // ==================== TESTIMONIALS ====================
  
  static const String _testimonialsCollection = 'testimonials';
  
  // Create testimonial
  static Future<String> createTestimonial(Testimonial testimonial) async {
    try {
      final ref = _database.ref(_testimonialsCollection);
      final newRef = ref.push();
      final now = DateTime.now().millisecondsSinceEpoch;
      
      final data = testimonial.copyWith(
        id: newRef.key!,
        createdAt: now,
        updatedAt: now,
      ).toMap();
      
      await newRef.set(data);
      return newRef.key!;
    } catch (e) {
      throw Exception('Failed to create testimonial: $e');
    }
  }
  
  // Update testimonial
  static Future<void> updateTestimonial(String id, Testimonial testimonial) async {
    try {
      final ref = _database.ref('$_testimonialsCollection/$id');
      final now = DateTime.now().millisecondsSinceEpoch;
      
      final data = testimonial.copyWith(
        updatedAt: now,
      ).toMap();
      
      await ref.update(data);
    } catch (e) {
      throw Exception('Failed to update testimonial: $e');
    }
  }
  
  // Delete testimonial
  static Future<void> deleteTestimonial(String id) async {
    try {
      final ref = _database.ref('$_testimonialsCollection/$id');
      await ref.remove();
    } catch (e) {
      throw Exception('Failed to delete testimonial: $e');
    }
  }
  
  // Get all testimonials
  static Stream<List<Testimonial>> getTestimonials() {
    return _database.ref(_testimonialsCollection).onValue.map((event) {
      final List<Testimonial> testimonials = [];
      
      if (event.snapshot.exists) {
        final data = event.snapshot.value as Map<dynamic, dynamic>;
        data.forEach((key, value) {
          if (value is Map<dynamic, dynamic>) {
            try {
              final testimonial = Testimonial.fromMap(
                Map<String, dynamic>.from(value),
                key.toString(),
              );
              testimonials.add(testimonial);
            } catch (e) {
              print('Error parsing testimonial $key: $e');
            }
          }
        });
      }
      
      testimonials.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return testimonials;
    });
  }
}
