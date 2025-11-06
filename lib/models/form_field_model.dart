
enum FieldType {
  string,
  multilineString,
  number,
  boolean,
  imageUrl,
  videoUrl,
  url,
  timestamp,
  stringArray,
  numberArray,
  object,
  array
}

class FormFieldModel {
  final String key;
  final String label;
  final FieldType type;
  final bool isRequired;
  final String? description;
  final dynamic defaultValue;
  final List<String>? options; // For dropdown/selection fields
  final int? maxLines; // For multiline text fields
  final double? minValue; // For number fields
  final double? maxValue; // For number fields
  final int? maxLength; // For string fields

  const FormFieldModel({
    required this.key,
    required this.label,
    required this.type,
    this.isRequired = false,
    this.description,
    this.defaultValue,
    this.options,
    this.maxLines,
    this.minValue,
    this.maxValue,
    this.maxLength,
  });

  factory FormFieldModel.fromJsonSchema(String key, String value) {
    // Parse the value description to determine field type
    FieldType fieldType = _parseFieldType(value);
    String label = _generateLabel(key);
    bool isRequired = !value.contains('optional');
    
    return FormFieldModel(
      key: key,
      label: label,
      type: fieldType,
      isRequired: isRequired,
      description: value,
    );
  }

  static FieldType _parseFieldType(String value) {
    if (value.contains('image URL') || value.contains('imageUrl')) {
      return FieldType.imageUrl;
    } else if (value.contains('video URL') || value.contains('videoUrl')) {
      return FieldType.videoUrl;
    } else if (value.contains('URL')) {
      return FieldType.url;
    } else if (value.contains('multiline text')) {
      return FieldType.multilineString;
    } else if (value.contains('number')) {
      return FieldType.number;
    } else if (value.contains('boolean')) {
      return FieldType.boolean;
    } else if (value.contains('timestamp')) {
      return FieldType.timestamp;
    } else if (value.contains('string array') || value.contains('array')) {
      return FieldType.stringArray;
    } else if (value.contains('number array')) {
      return FieldType.numberArray;
    } else if (value.contains('object')) {
      return FieldType.object;
    } else {
      return FieldType.string;
    }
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

class FormSchema {
  final String name;
  final List<FormFieldModel> fields;
  final bool isArray;

  const FormSchema({
    required this.name,
    required this.fields,
    this.isArray = false,
  });
}
