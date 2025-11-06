import 'package:firebase_database/firebase_database.dart';
import '../models/travel_post.dart';
import '../models/company_info.dart';
import '../models/visa_processing.dart';

class RealtimeDatabaseService {
  static const String _travelPostsCollection = 'travel_posts';
  static const String _companyInfoCollection = 'company_info';
  static const String _visaProcessingCollection = 'visa_processing';
  final FirebaseDatabase _database = FirebaseDatabase.instance;

  // Create a new travel post
  Future<String> createTravelPost(TravelPost post) async {
    try {
      final ref = _database.ref(_travelPostsCollection);
      final newPostRef = ref.push();
      await newPostRef.set(post.toMap());
      return newPostRef.key!;
    } catch (e) {
      throw Exception('Failed to create travel post: $e');
    }
  }

  // Read all travel posts
  Stream<List<TravelPost>> getTravelPosts() {
    return _database.ref(_travelPostsCollection).onValue.map((event) {
      if (event.snapshot.value == null) {
        return <TravelPost>[];
      }
      
      final Map<dynamic, dynamic> data = event.snapshot.value as Map<dynamic, dynamic>;
      final List<TravelPost> posts = [];
      
      data.forEach((key, value) {
        if (value is Map<dynamic, dynamic>) {
          posts.add(TravelPost.fromMap(Map<String, dynamic>.from(value), key));
        }
      });
      
      // Sort by createdAt descending
      posts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return posts;
    });
  }

  // Read a single travel post by ID
  Future<TravelPost?> getTravelPost(String id) async {
    try {
      final snapshot = await _database.ref('$_travelPostsCollection/$id').get();
      if (snapshot.exists) {
        final data = snapshot.value as Map<dynamic, dynamic>;
        return TravelPost.fromMap(Map<String, dynamic>.from(data), id);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get travel post: $e');
    }
  }

  // Update a travel post
  Future<void> updateTravelPost(String id, TravelPost post) async {
    try {
      await _database.ref('$_travelPostsCollection/$id').update(post.toMap());
    } catch (e) {
      throw Exception('Failed to update travel post: $e');
    }
  }

  // Delete a travel post
  Future<void> deleteTravelPost(String id) async {
    try {
      await _database.ref('$_travelPostsCollection/$id').remove();
    } catch (e) {
      throw Exception('Failed to delete travel post: $e');
    }
  }

  // Search travel posts by location
  Stream<List<TravelPost>> searchTravelPostsByLocation(String location) {
    return _database.ref(_travelPostsCollection).onValue.map((event) {
      if (event.snapshot.value == null) {
        return <TravelPost>[];
      }
      
      final Map<dynamic, dynamic> data = event.snapshot.value as Map<dynamic, dynamic>;
      final List<TravelPost> posts = [];
      
      data.forEach((key, value) {
        if (value is Map<dynamic, dynamic>) {
          final post = TravelPost.fromMap(Map<String, dynamic>.from(value), key);
          if (post.location.toLowerCase().contains(location.toLowerCase())) {
            posts.add(post);
          }
        }
      });
      
      // Sort by createdAt descending
      posts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return posts;
    });
  }

  // Get travel posts by rating
  Stream<List<TravelPost>> getTravelPostsByRating(double minRating) {
    return _database.ref(_travelPostsCollection).onValue.map((event) {
      if (event.snapshot.value == null) {
        return <TravelPost>[];
      }
      
      final Map<dynamic, dynamic> data = event.snapshot.value as Map<dynamic, dynamic>;
      final List<TravelPost> posts = [];
      
      data.forEach((key, value) {
        if (value is Map<dynamic, dynamic>) {
          final post = TravelPost.fromMap(Map<String, dynamic>.from(value), key);
          if (post.rating != null && post.rating! >= minRating) {
            posts.add(post);
          }
        }
      });
      
      // Sort by rating descending, then by createdAt descending
      posts.sort((a, b) {
        if (a.rating != null && b.rating != null) {
          final ratingComparison = b.rating!.compareTo(a.rating!);
          if (ratingComparison != 0) return ratingComparison;
        }
        return b.createdAt.compareTo(a.createdAt);
      });
      return posts;
    });
  }

  // ==================== COMPANY INFO CRUD OPERATIONS ====================

  // Create or update company info (only one company info record)
  Future<void> saveCompanyInfo(CompanyInfo companyInfo) async {
    try {
      await _database.ref(_companyInfoCollection).set(companyInfo.toMap());
    } catch (e) {
      throw Exception('Failed to save company info: $e');
    }
  }

  // Get company info
  Stream<CompanyInfo?> getCompanyInfo() {
    return _database.ref(_companyInfoCollection).onValue.map((event) {
      if (event.snapshot.value == null) {
        return null;
      }
      
      final data = event.snapshot.value as Map<dynamic, dynamic>;
      return CompanyInfo.fromMap(Map<String, dynamic>.from(data), 'company_info');
    });
  }

  // ==================== VISA PROCESSING CRUD OPERATIONS ====================

  // Create a new visa processing entry
  Future<String> createVisaProcessing(VisaProcessing visa) async {
    try {
      final ref = _database.ref(_visaProcessingCollection);
      final newVisaRef = ref.push();
      await newVisaRef.set(visa.toMap());
      return newVisaRef.key!;
    } catch (e) {
      throw Exception('Failed to create visa processing: $e');
    }
  }

  // Read all visa processing entries
  Stream<List<VisaProcessing>> getVisaProcessingList() {
    return _database.ref(_visaProcessingCollection).onValue.map((event) {
      if (event.snapshot.value == null) {
        return <VisaProcessing>[];
      }
      
      final Map<dynamic, dynamic> data = event.snapshot.value as Map<dynamic, dynamic>;
      final List<VisaProcessing> visas = [];
      
      data.forEach((key, value) {
        if (value is Map<dynamic, dynamic>) {
          visas.add(VisaProcessing.fromMap(Map<String, dynamic>.from(value), key));
        }
      });
      
      // Sort by createdAt descending
      visas.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return visas;
    });
  }

  // Read a single visa processing entry by ID
  Future<VisaProcessing?> getVisaProcessing(String id) async {
    try {
      final snapshot = await _database.ref('$_visaProcessingCollection/$id').get();
      if (snapshot.exists) {
        final data = snapshot.value as Map<dynamic, dynamic>;
        return VisaProcessing.fromMap(Map<String, dynamic>.from(data), id);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get visa processing: $e');
    }
  }

  // Update a visa processing entry
  Future<void> updateVisaProcessing(String id, VisaProcessing visa) async {
    try {
      await _database.ref('$_visaProcessingCollection/$id').update(visa.toMap());
    } catch (e) {
      throw Exception('Failed to update visa processing: $e');
    }
  }

  // Delete a visa processing entry
  Future<void> deleteVisaProcessing(String id) async {
    try {
      await _database.ref('$_visaProcessingCollection/$id').remove();
    } catch (e) {
      throw Exception('Failed to delete visa processing: $e');
    }
  }

  // Search visa processing by visa type
  Stream<List<VisaProcessing>> searchVisaProcessingByType(String visaType) {
    return _database.ref(_visaProcessingCollection).onValue.map((event) {
      if (event.snapshot.value == null) {
        return <VisaProcessing>[];
      }
      
      final Map<dynamic, dynamic> data = event.snapshot.value as Map<dynamic, dynamic>;
      final List<VisaProcessing> visas = [];
      
      data.forEach((key, value) {
        if (value is Map<dynamic, dynamic>) {
          final visa = VisaProcessing.fromMap(Map<String, dynamic>.from(value), key);
          if (visa.visaType.toLowerCase().contains(visaType.toLowerCase())) {
            visas.add(visa);
          }
        }
      });
      
      // Sort by createdAt descending
      visas.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return visas;
    });
  }

  // Migrate old visaRules to new requirements format
  Future<void> migrateVisaRulesToRequirements() async {
    try {
      final snapshot = await _database.ref(_visaProcessingCollection).get();
      if (snapshot.exists) {
        final Map<dynamic, dynamic> data = snapshot.value as Map<dynamic, dynamic>;
        
        for (String key in data.keys) {
          final Map<dynamic, dynamic> visaData = Map<dynamic, dynamic>.from(data[key]);
          
          // Check if this entry has old visaRules but no requirements
          if (visaData.containsKey('visaRules') && 
              !visaData.containsKey('requirements') &&
              visaData['visaRules'] != null &&
              visaData['visaRules'].toString().trim().isNotEmpty) {
            
            // Convert visaRules to requirements array
            final String visaRules = visaData['visaRules'].toString();
            final List<String> requirements = [visaRules];
            
            // Update the entry with requirements field
            await _database.ref('$_visaProcessingCollection/$key').update({
              'requirements': requirements,
            });
            
            print('Migrated visa $key: visaRules -> requirements');
          }
        }
      }
    } catch (e) {
      print('Migration error: $e');
    }
  }
}