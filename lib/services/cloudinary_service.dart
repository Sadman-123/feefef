import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:crypto/crypto.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:file_picker/file_picker.dart';
import 'package:universal_html/html.dart' as html;

class CloudinaryService {
  static const String _cloudName = 'dij3dbigb'; 
  static const String _apiKey = '791181883228891';
  static const String _apiSecret = 'dCJTCLiE23c0EYhw9K743y7OwRk';
  static const String _baseUrl = 'https://api.cloudinary.com/v1_1/$_cloudName';
  
  final ImagePicker _picker = ImagePicker();
  
  // Web-specific image storage
  Uint8List? _webImageBytes;
  String? _webImageName;

  // Pick image from gallery or camera with permission checking
  Future<File?> pickImage({ImageSource source = ImageSource.gallery}) async {
    try {
      // Web-specific image picking
      if (kIsWeb) {
        return await _pickImageWeb();
      }
      
      // Check permissions first for mobile platforms
      bool hasPermission = false;
      
      if (source == ImageSource.camera) {
        final cameraStatus = await Permission.camera.status;
        if (cameraStatus.isGranted) {
          hasPermission = true;
        } else {
          throw Exception('Camera permission not granted. Please enable camera permission in app settings.');
        }
      } else {
        // For Android, check storage permission for photo library access
        // For iOS, check photos permission
        PermissionStatus photosStatus;
        if (defaultTargetPlatform == TargetPlatform.android) {
          photosStatus = await Permission.storage.status;
        } else {
          photosStatus = await Permission.photos.status;
        }
        
        if (photosStatus.isGranted) {
          hasPermission = true;
        } else {
          throw Exception('Photo library permission not granted. Please enable photo library permission in app settings.');
        }
      }

      if (!hasPermission) {
        throw Exception('Required permissions not granted. Please check app settings.');
      }

      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
        requestFullMetadata: false,
      );
      
      if (image != null) {
        return File(image.path);
      }
      return null;
    } catch (e) {
      // More specific error handling
      if (e.toString().contains('permission')) {
        throw Exception('Permission issue: ${e.toString()}');
      } else if (e.toString().contains('No image selected')) {
        return null; // User cancelled, not an error
      } else {
        throw Exception('Failed to pick image: ${e.toString()}');
      }
    }
  }

  // Pick image from gallery or camera without permission checking (permissions handled externally)
  Future<File?> pickImageWithoutPermissionCheck({ImageSource source = ImageSource.gallery}) async {
    try {
      // Web-specific image picking
      if (kIsWeb) {
        return await _pickImageWeb();
      }
      
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
        requestFullMetadata: false,
      );
      
      if (image != null) {
        return File(image.path);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to pick image: $e');
    }
  }

  // Web-specific image picking using file_picker
  Future<File?> _pickImageWeb() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
        withData: true,
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;
        if (file.bytes != null) {
          // For web, we'll store the bytes and return null
          // The actual upload will be handled differently
          _webImageBytes = file.bytes!;
          _webImageName = file.name;
          return null; // Return null to indicate web image
        }
      }
      return null;
    } catch (e) {
      throw Exception('Failed to pick image on web: $e');
    }
  }

  // Upload image to Cloudinary
  Future<String> uploadImage(File imageFile, String folder) async {
    try {
      final uri = Uri.parse('$_baseUrl/image/upload');
      
      // Create multipart request
      final request = http.MultipartRequest('POST', uri);
      
      // Use unsigned upload with upload preset
      request.fields['upload_preset'] = 'boss232'; // This should be created in your Cloudinary dashboard
      request.fields['folder'] = folder;
      
      // Add the image file
      request.files.add(await http.MultipartFile.fromPath('file', imageFile.path));
      
      // Debug logging
      print('Cloudinary Upload Debug (Unsigned):');
      print('Cloud Name: $_cloudName');
      print('URL: $uri');
      print('Request Fields: ${request.fields}');
      print('Request Headers: ${request.headers}');
      
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      
      print('Response Status: ${response.statusCode}');
      print('Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        return responseData['secure_url'];
      } else {
        throw Exception('Failed to upload image: ${response.body}');
      }
    } catch (e) {
      throw Exception('Failed to upload image: $e');
    }
  }

  // Generate signature for Cloudinary authentication
  String _generateSignature(Map<String, String> params) {
    // Remove api_key from params as it's not included in signature generation
    final cleanParams = Map<String, String>.from(params);
    cleanParams.remove('api_key');
    
    // Sort parameters by key
    final sortedParams = Map.fromEntries(
      cleanParams.entries.toList()..sort((a, b) => a.key.compareTo(b.key))
    );
    
    // Create signature string (parameters + secret)
    final signatureString = sortedParams.entries
        .map((e) => '${e.key}=${e.value}')
        .join('&') + _apiSecret;
    
    // Generate SHA1 hash (Cloudinary uses SHA1)
    final bytes = utf8.encode(signatureString);
    final digest = sha1.convert(bytes);
    return digest.toString();
  }

  // Upload company logo
  Future<String> uploadCompanyLogo(File imageFile) async {
    return await uploadImage(imageFile, 'company');
  }

  // Upload visa thumbnail
  Future<String> uploadVisaThumbnail(File imageFile) async {
    return await uploadImage(imageFile, 'visas');
  }

  // Delete image from Cloudinary
  Future<void> deleteImage(String publicId) async {
    try {
      final uri = Uri.parse('$_baseUrl/image/destroy');
      
      final request = http.MultipartRequest('POST', uri);
      request.fields['api_key'] = _apiKey;
      request.fields['timestamp'] = DateTime.now().millisecondsSinceEpoch.toString();
      request.fields['public_id'] = publicId;
      
      final signature = _generateSignature(request.fields);
      request.fields['signature'] = signature;
      
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      
      if (response.statusCode != 200) {
        throw Exception('Failed to delete image: ${response.body}');
      }
    } catch (e) {
      throw Exception('Failed to delete image: $e');
    }
  }

  // Extract public ID from Cloudinary URL
  String extractPublicId(String cloudinaryUrl) {
    final uri = Uri.parse(cloudinaryUrl);
    final pathSegments = uri.pathSegments;
    if (pathSegments.length >= 3) {
      return '${pathSegments[1]}/${pathSegments[2].split('.')[0]}';
    }
    throw Exception('Invalid Cloudinary URL');
  }

  // Upload web image bytes directly to Cloudinary
  Future<String> uploadWebImage(Uint8List imageBytes, String fileName, String folder) async {
    try {
      final uri = Uri.parse('$_baseUrl/image/upload');
      
      // Create multipart request
      final request = http.MultipartRequest('POST', uri);
      
      // Use unsigned upload with upload preset
      request.fields['upload_preset'] = 'boss232';
      request.fields['folder'] = folder;
      
      // Add the image bytes as a file
      request.files.add(http.MultipartFile.fromBytes(
        'file',
        imageBytes,
        filename: fileName,
      ));
      
      // Debug logging
      print('Cloudinary Upload Debug (Web):');
      print('Cloud Name: $_cloudName');
      print('URL: $uri');
      print('Request Fields: ${request.fields}');
      print('File Name: $fileName');
      print('File Size: ${imageBytes.length} bytes');
      
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      
      print('Response Status: ${response.statusCode}');
      print('Response Body: ${response.body}');
      
      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        return responseData['secure_url'];
      } else {
        throw Exception('Failed to upload image: ${response.body}');
      }
    } catch (e) {
      throw Exception('Failed to upload web image: $e');
    }
  }

  // Get web image bytes (for use in forms)
  Uint8List? getWebImageBytes() => _webImageBytes;
  String? getWebImageName() => _webImageName;
}
