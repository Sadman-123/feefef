import 'package:firebase_database/firebase_database.dart';
import '../models/travel_post.dart';

class RealtimeDatabaseService {
  static const String _collection = 'travel_posts';
  final FirebaseDatabase _database = FirebaseDatabase.instance;

  // Create a new travel post
  Future<String> createTravelPost(TravelPost post) async {
    try {
      final ref = _database.ref(_collection);
      final newPostRef = ref.push();
      await newPostRef.set(post.toMap());
      return newPostRef.key!;
    } catch (e) {
      throw Exception('Failed to create travel post: $e');
    }
  }

  // Read all travel posts
  Stream<List<TravelPost>> getTravelPosts() {
    return _database.ref(_collection).onValue.map((event) {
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
      final snapshot = await _database.ref('$_collection/$id').get();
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
      await _database.ref('$_collection/$id').update(post.toMap());
    } catch (e) {
      throw Exception('Failed to update travel post: $e');
    }
  }

  // Delete a travel post
  Future<void> deleteTravelPost(String id) async {
    try {
      await _database.ref('$_collection/$id').remove();
    } catch (e) {
      throw Exception('Failed to delete travel post: $e');
    }
  }

  // Search travel posts by location
  Stream<List<TravelPost>> searchTravelPostsByLocation(String location) {
    return _database.ref(_collection).onValue.map((event) {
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
    return _database.ref(_collection).onValue.map((event) {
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
}