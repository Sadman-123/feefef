import 'dart:io';
import 'package:firebase_database/firebase_database.dart';
import 'cloudinary_service.dart';

class FirebaseFormService {
  static final FirebaseDatabase _database = FirebaseDatabase.instance;
  static final CloudinaryService _cloudinaryService = CloudinaryService();

  /// Upload image to Cloudinary and return the download URL
  static Future<String> uploadImage(File imageFile, String collectionName, String fieldName) async {
    try {
      // Use Cloudinary service to upload image
      final folder = '$collectionName/$fieldName';
      final downloadUrl = await _cloudinaryService.uploadImage(imageFile, folder);
      return downloadUrl;
    } catch (e) {
      throw Exception('Failed to upload image to Cloudinary: $e');
    }
  }

  /// Upload multiple images and return their URLs
  static Future<List<String>> uploadImages(List<File> imageFiles, String collectionName, String fieldName) async {
    try {
      List<String> urls = [];
      for (File imageFile in imageFiles) {
        final url = await uploadImage(imageFile, collectionName, fieldName);
        urls.add(url);
      }
      return urls;
    } catch (e) {
      throw Exception('Failed to upload images to Cloudinary: $e');
    }
  }

  /// Save form data to Firebase Realtime Database
  static Future<void> saveFormData(String collectionName, Map<String, dynamic> data) async {
    try {
      final ref = _database.ref(collectionName);
      
      // If it's an array collection, push to get auto-generated key
      if (collectionName.endsWith('s') || collectionName.contains('_list')) {
        await ref.push().set(data);
      } else {
        // For single object collections, set directly
        await ref.set(data);
      }
    } catch (e) {
      throw Exception('Failed to save form data: $e');
    }
  }

  /// Update existing form data in Firebase
  static Future<void> updateFormData(String collectionName, String itemId, Map<String, dynamic> data) async {
    try {
      final ref = _database.ref('$collectionName/$itemId');
      await ref.update(data);
    } catch (e) {
      throw Exception('Failed to update form data: $e');
    }
  }

  /// Get form data from Firebase
  static Future<Map<String, dynamic>?> getFormData(String collectionName, String itemId) async {
    try {
      final ref = _database.ref('$collectionName/$itemId');
      final snapshot = await ref.get();
      
      if (snapshot.exists) {
        return Map<String, dynamic>.from(snapshot.value as Map);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get form data: $e');
    }
  }

  /// Get all items from a collection
  static Future<List<Map<String, dynamic>>> getAllFormData(String collectionName) async {
    try {
      final ref = _database.ref(collectionName);
      final snapshot = await ref.get();
      
      if (snapshot.exists) {
        final data = snapshot.value as Map;
        List<Map<String, dynamic>> items = [];
        
        data.forEach((key, value) {
          if (value is Map) {
            items.add({
              'id': key,
              ...Map<String, dynamic>.from(value),
            });
          }
        });
        
        return items;
      }
      return [];
    } catch (e) {
      throw Exception('Failed to get all form data: $e');
    }
  }

  /// Delete form data from Firebase
  static Future<void> deleteFormData(String collectionName, String itemId) async {
    try {
      final ref = _database.ref('$collectionName/$itemId');
      await ref.remove();
    } catch (e) {
      throw Exception('Failed to delete form data: $e');
    }
  }

  /// Process form data with automatic image uploads
  static Future<Map<String, dynamic>> processFormData(
    Map<String, dynamic> formData,
    Map<String, File?> imageFiles,
    String collectionName,
  ) async {
    try {
      final processedData = Map<String, dynamic>.from(formData);
      
      // Upload images and replace file paths with URLs
      for (String fieldName in imageFiles.keys) {
        final imageFile = imageFiles[fieldName];
        if (imageFile != null) {
          final imageUrl = await uploadImage(imageFile, collectionName, fieldName);
          processedData[fieldName] = imageUrl;
        }
      }
      
      return processedData;
    } catch (e) {
      throw Exception('Failed to process form data: $e');
    }
  }
}
