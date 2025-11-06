import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/form_field_model.dart';

class JsonSchemaParser {
  static Future<FormSchema> parseSchemaFromFile(String fileName) async {
    try {
      final String jsonString = await rootBundle.loadString('lib/requirements/$fileName');
      final Map<String, dynamic> jsonData = json.decode(jsonString);
      
      return _parseSchema(jsonData, fileName.replaceAll('.json', ''));
    } catch (e) {
      throw Exception('Failed to parse schema from $fileName: $e');
    }
  }

  static FormSchema parseSchemaFromJson(Map<String, dynamic> jsonData, String schemaName) {
    return _parseSchema(jsonData, schemaName);
  }

  static FormSchema _parseSchema(Map<String, dynamic> jsonData, String schemaName) {
    List<FormFieldModel> fields = [];
    bool isArray = false;

    // Check if the root is an array
    if (jsonData.values.first is List) {
      isArray = true;
      // For arrays, get the schema from the first item
      List<dynamic> arrayData = jsonData.values.first as List;
      if (arrayData.isNotEmpty && arrayData.first is Map<String, dynamic>) {
        Map<String, dynamic> firstItem = arrayData.first as Map<String, dynamic>;
        fields = _parseFields(firstItem);
      }
    } else {
      // For objects, parse the fields directly
      Map<String, dynamic> objectData = jsonData.values.first as Map<String, dynamic>;
      fields = _parseFields(objectData);
    }

    return FormSchema(
      name: schemaName,
      fields: fields,
      isArray: isArray,
    );
  }

  static List<FormFieldModel> _parseFields(Map<String, dynamic> data) {
    List<FormFieldModel> fields = [];

    data.forEach((key, value) {
      // Skip system fields
      if (_shouldSkipField(key)) {
        return;
      }

      if (value is String) {
        // Handle string descriptions like "string (image URL)"
        fields.add(FormFieldModel.fromJsonSchema(key, value));
      } else if (value is Map<String, dynamic>) {
        // Handle nested objects
        fields.add(FormFieldModel(
          key: key,
          label: _generateLabel(key),
          type: FieldType.object,
          description: 'Nested object',
        ));
      } else if (value is List) {
        // Handle arrays
        fields.add(FormFieldModel(
          key: key,
          label: _generateLabel(key),
          type: FieldType.stringArray,
          description: 'Array of items',
        ));
      } else {
        // Handle other types
        FieldType fieldType = _inferFieldType(value);
        fields.add(FormFieldModel(
          key: key,
          label: _generateLabel(key),
          type: fieldType,
          description: value.runtimeType.toString(),
        ));
      }
    });

    return fields;
  }

  static bool _shouldSkipField(String key) {
    // Skip fields that are typically auto-generated or system fields
    final skipFields = [
      'id',
      'createdAt',
      'updatedAt',
      'isActive',
    ];
    
    // Also skip fields that end with 'Id' (like userId, categoryId, etc.)
    if (key.toLowerCase().endsWith('id') && key.toLowerCase() != 'id') {
      return true;
    }
    
    // Skip image URL fields as they will be handled automatically
    if (key.toLowerCase().contains('image') && key.toLowerCase().contains('url')) {
      return true;
    }
    
    return skipFields.contains(key.toLowerCase());
  }

  static FieldType _inferFieldType(dynamic value) {
    if (value is String) {
      return FieldType.string;
    } else if (value is int || value is double) {
      return FieldType.number;
    } else if (value is bool) {
      return FieldType.boolean;
    } else if (value is List) {
      return FieldType.stringArray;
    } else if (value is Map) {
      return FieldType.object;
    } else {
      return FieldType.string;
    }
  }

  // Get all available schema files
  static List<String> getAvailableSchemas() {
    return [
      'about_content.json',
      'company_info.json',
      'hero_content.json',
      'destinations.json',
      'testimonials.json',
      'visa_packages.json',
      'exclusive_offers.json',
      'footer_content.json',
      'bookings.json',
      'contact_submissions.json',
      'newsletter_subscriptions.json',
    ];
  }

  static String _generateLabel(String key) {
    // Convert camelCase or snake_case to readable label
    String label = key
        .replaceAllMapped(RegExp(r'([A-Z])'), (match) => ' ${match.group(1)}')
        .replaceAll('_', ' ')
        .trim();
    
    // Capitalize first letter
    if (label.isNotEmpty) {
      label = label[0].toUpperCase() + label.substring(1);
    }
    
    return label;
  }
}
