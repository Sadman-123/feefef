import 'package:flutter/material.dart';
import 'dart:io';
import 'dart:typed_data';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/foundation.dart';
import '../models/form_field_model.dart';
import '../services/firebase_form_service.dart';
import '../services/cloudinary_service.dart';

class DynamicFormWidget extends StatefulWidget {
  final List<FormFieldModel> fields;
  final Map<String, dynamic>? initialData;
  final Function(Map<String, dynamic>) onFormChanged;
  final Function(Map<String, dynamic>) onFormSubmitted;
  final String collectionName;

  const DynamicFormWidget({
    super.key,
    required this.fields,
    this.initialData,
    required this.onFormChanged,
    required this.onFormSubmitted,
    required this.collectionName,
  });

  @override
  State<DynamicFormWidget> createState() => _DynamicFormWidgetState();
}

class _DynamicFormWidgetState extends State<DynamicFormWidget> {
  final Map<String, dynamic> _formData = {};
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, File?> _imageFiles = {};
  final Map<String, Uint8List?> _imageBytes = {}; // For web image preview
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final CloudinaryService _cloudinaryService = CloudinaryService();

  @override
  void initState() {
    super.initState();
    _initializeForm();
  }

  void _initializeForm() {
    for (var field in widget.fields) {
      // Initialize form data
      _formData[field.key] = widget.initialData?[field.key] ?? field.defaultValue ?? _getDefaultValue(field.type);
      
      // Initialize controllers for text fields
      if (_needsController(field.type)) {
        _controllers[field.key] = TextEditingController(
          text: _formData[field.key]?.toString() ?? '',
        );
      }
    }
  }

  dynamic _getDefaultValue(FieldType type) {
    switch (type) {
      case FieldType.string:
      case FieldType.multilineString:
      case FieldType.imageUrl:
      case FieldType.videoUrl:
      case FieldType.url:
        return '';
      case FieldType.number:
        return 0;
      case FieldType.boolean:
        return false;
      case FieldType.timestamp:
        return DateTime.now().millisecondsSinceEpoch;
      case FieldType.stringArray:
      case FieldType.numberArray:
        return [];
      case FieldType.object:
        return {};
      case FieldType.array:
        return [];
    }
  }

  bool _needsController(FieldType type) {
    return [
      FieldType.string,
      FieldType.multilineString,
      FieldType.imageUrl,
      FieldType.videoUrl,
      FieldType.url,
      FieldType.number,
    ].contains(type);
  }

  @override
  void dispose() {
    for (var controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          ...widget.fields.map((field) => _buildFieldWidget(field)),
          const SizedBox(height: 32),
          _buildActionButtons(),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: _submitForm,
          icon: const Icon(Icons.check, size: 20),
          label: const Text(
            'Submit',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue[600],
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 0,
          ),
        ),
      ),
    );
  }

  Widget _buildFieldWidget(FormFieldModel field) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(
          color: Colors.grey.withValues(alpha: 0.1),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: _getFieldColor(field.type).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  _getFieldIcon(field.type),
                  size: 20,
                  color: _getFieldColor(field.type),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      field.label,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[800],
                      ),
                    ),
                    if (field.description != null)
                      Text(
                        field.description!,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                          height: 1.3,
                        ),
                      ),
                  ],
                ),
              ),
              if (field.isRequired)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Required',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: Colors.red[600],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          _buildInputWidget(field),
        ],
      ),
    );
  }

  Color _getFieldColor(FieldType type) {
    switch (type) {
      case FieldType.string:
      case FieldType.multilineString:
        return Colors.blue;
      case FieldType.number:
        return Colors.green;
      case FieldType.boolean:
        return Colors.orange;
      case FieldType.imageUrl:
      case FieldType.videoUrl:
        return Colors.purple;
      case FieldType.url:
        return Colors.teal;
      case FieldType.timestamp:
        return Colors.indigo;
      case FieldType.stringArray:
      case FieldType.numberArray:
        return Colors.pink;
      case FieldType.object:
      case FieldType.array:
        return Colors.brown;
    }
  }

  IconData _getFieldIcon(FieldType type) {
    switch (type) {
      case FieldType.string:
        return Icons.text_fields;
      case FieldType.multilineString:
        return Icons.notes;
      case FieldType.number:
        return Icons.numbers;
      case FieldType.boolean:
        return Icons.toggle_on;
      case FieldType.imageUrl:
        return Icons.image;
      case FieldType.videoUrl:
        return Icons.video_library;
      case FieldType.url:
        return Icons.link;
      case FieldType.timestamp:
        return Icons.schedule;
      case FieldType.stringArray:
        return Icons.list;
      case FieldType.numberArray:
        return Icons.format_list_numbered;
      case FieldType.object:
        return Icons.folder;
      case FieldType.array:
        return Icons.view_list;
    }
  }

  Widget _buildInputWidget(FormFieldModel field) {
    switch (field.type) {
      case FieldType.string:
        return _buildTextField(field, maxLines: 1);
      case FieldType.multilineString:
        return _buildTextField(field, maxLines: field.maxLines ?? 3);
      case FieldType.number:
        return _buildNumberField(field);
      case FieldType.boolean:
        return _buildCheckboxField(field);
      case FieldType.imageUrl:
        return _buildImageField(field);
      case FieldType.videoUrl:
        return _buildTextField(field, maxLines: 1);
      case FieldType.url:
        return _buildTextField(field, maxLines: 1);
      case FieldType.timestamp:
        return _buildDateTimeField(field);
      case FieldType.stringArray:
        return _buildStringArrayField(field);
      case FieldType.numberArray:
        return _buildNumberArrayField(field);
      case FieldType.object:
        return _buildObjectField(field);
      case FieldType.array:
        return _buildArrayField(field);
    }
  }

  Widget _buildTextField(FormFieldModel field, {int maxLines = 1}) {
    return TextFormField(
      controller: _controllers[field.key],
      maxLines: maxLines,
      maxLength: field.maxLength,
      decoration: InputDecoration(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _getFieldColor(field.type), width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red, width: 2),
        ),
        filled: true,
        fillColor: Colors.grey.withValues(alpha: 0.05),
        hintText: 'Enter ${field.label.toLowerCase()}',
        hintStyle: TextStyle(color: Colors.grey[500]),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      validator: field.isRequired ? (value) {
        if (value == null || value.isEmpty) {
          return '${field.label} is required';
        }
        return null;
      } : null,
      onChanged: (value) {
        _formData[field.key] = value;
        widget.onFormChanged(_formData);
      },
    );
  }

  Widget _buildNumberField(FormFieldModel field) {
    return TextFormField(
      controller: _controllers[field.key],
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _getFieldColor(field.type), width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red, width: 2),
        ),
        filled: true,
        fillColor: Colors.grey.withValues(alpha: 0.05),
        hintText: 'Enter ${field.label.toLowerCase()}',
        hintStyle: TextStyle(color: Colors.grey[500]),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        prefixIcon: Icon(
          Icons.numbers,
          color: _getFieldColor(field.type),
        ),
      ),
      validator: field.isRequired ? (value) {
        if (value == null || value.isEmpty) {
          return '${field.label} is required';
        }
        if (double.tryParse(value) == null) {
          return 'Please enter a valid number';
        }
        return null;
      } : null,
      onChanged: (value) {
        _formData[field.key] = double.tryParse(value) ?? 0;
        widget.onFormChanged(_formData);
      },
    );
  }

  Widget _buildCheckboxField(FormFieldModel field) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.grey.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Transform.scale(
            scale: 1.2,
            child: Checkbox(
              value: _formData[field.key] ?? false,
              onChanged: (value) {
                setState(() {
                  _formData[field.key] = value ?? false;
                });
                widget.onFormChanged(_formData);
              },
              activeColor: _getFieldColor(field.type),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              field.label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Colors.grey[800],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageField(FormFieldModel field) {
    return Column(
      children: [
        // Image Preview
        Container(
          height: 200,
          width: double.infinity,
          decoration: BoxDecoration(
            border: Border.all(
              color: Colors.grey.withOpacity(0.3),
              width: 2,
            ),
            borderRadius: BorderRadius.circular(12),
            color: Colors.grey.withOpacity(0.05),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: (_imageFiles[field.key] != null || (kIsWeb && _imageBytes[field.key] != null))
                ? _buildImagePreview(field.key)
                : _formData[field.key] != null && _formData[field.key].toString().isNotEmpty
                    ? Image.network(
                        _formData[field.key],
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return _buildImagePlaceholder();
                        },
                      )
                    : _buildImagePlaceholder(),
          ),
        ),
        const SizedBox(height: 16),
        
        // Pick Image Button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => _pickImage(field.key),
            icon: const Icon(Icons.camera_alt, size: 20),
            label: const Text(
              'Pick Image from Gallery',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: _getFieldColor(field.type),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
          ),
        ),
        
        // Info text
        const SizedBox(height: 8),
        Text(
          'Image will be automatically uploaded to Cloudinary',
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
            fontStyle: FontStyle.italic,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildImagePlaceholder() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.image_outlined,
            size: 48,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 8),
          Text(
            'No image selected',
            style: TextStyle(
              color: Colors.grey[500],
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateTimeField(FormFieldModel field) {
    return InkWell(
      onTap: () => _selectDateTime(field),
      child: InputDecorator(
        decoration: InputDecoration(
          border: const OutlineInputBorder(),
          labelText: field.label,
        ),
        child: Text(
          _formData[field.key] != null
              ? DateTime.fromMillisecondsSinceEpoch(_formData[field.key]).toString()
              : 'Select date and time',
        ),
      ),
    );
  }

  Widget _buildStringArrayField(FormFieldModel field) {
    List<String> items = List<String>.from(_formData[field.key] ?? []);
    
    return Column(
      children: [
        ...items.asMap().entries.map((entry) {
          int index = entry.key;
          String item = entry.value;
          return Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: item,
                  decoration: InputDecoration(
                    border: const OutlineInputBorder(),
                    labelText: 'Item ${index + 1}',
                  ),
                  onChanged: (value) {
                    items[index] = value;
                    _formData[field.key] = items;
                    widget.onFormChanged(_formData);
                  },
                ),
              ),
              IconButton(
                onPressed: () {
                  setState(() {
                    items.removeAt(index);
                    _formData[field.key] = items;
                  });
                  widget.onFormChanged(_formData);
                },
                icon: const Icon(Icons.delete),
              ),
            ],
          );
        }),
        ElevatedButton.icon(
          onPressed: () {
            setState(() {
              items.add('');
              _formData[field.key] = items;
            });
            widget.onFormChanged(_formData);
          },
          icon: const Icon(Icons.add),
          label: const Text('Add Item'),
        ),
      ],
    );
  }

  Widget _buildNumberArrayField(FormFieldModel field) {
    List<dynamic> items = List.from(_formData[field.key] ?? []);
    
    return Column(
      children: [
        ...items.asMap().entries.map((entry) {
          int index = entry.key;
          dynamic item = entry.value;
          return Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: item.toString(),
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    border: const OutlineInputBorder(),
                    labelText: 'Number ${index + 1}',
                  ),
                  onChanged: (value) {
                    items[index] = double.tryParse(value) ?? 0;
                    _formData[field.key] = items;
                    widget.onFormChanged(_formData);
                  },
                ),
              ),
              IconButton(
                onPressed: () {
                  setState(() {
                    items.removeAt(index);
                    _formData[field.key] = items;
                  });
                  widget.onFormChanged(_formData);
                },
                icon: const Icon(Icons.delete),
              ),
            ],
          );
        }),
        ElevatedButton.icon(
          onPressed: () {
            setState(() {
              items.add(0);
              _formData[field.key] = items;
            });
            widget.onFormChanged(_formData);
          },
          icon: const Icon(Icons.add),
          label: const Text('Add Number'),
        ),
      ],
    );
  }

  Widget _buildObjectField(FormFieldModel field) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        'Object field: ${field.label}\n(Complex objects will be handled in future updates)',
        style: TextStyle(color: Colors.grey[600]),
      ),
    );
  }

  Widget _buildArrayField(FormFieldModel field) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        'Array field: ${field.label}\n(Complex arrays will be handled in future updates)',
        style: TextStyle(color: Colors.grey[600]),
      ),
    );
  }

  Future<void> _pickImage(String fieldKey) async {
    try {
      // Try to pick image directly first
      final File? imageFile = await _cloudinaryService.pickImageWithoutPermissionCheck();
      
      if (imageFile != null) {
        setState(() {
          _imageFiles[fieldKey] = imageFile;
          _formData[fieldKey] = imageFile.path; // Store local path temporarily
          
          // For web, also store image bytes for preview
          if (kIsWeb) {
            _loadImageBytes(fieldKey, imageFile);
          }
        });
        widget.onFormChanged(_formData);
      } else if (kIsWeb) {
        // For web, check if we have web image bytes
        final webImageBytes = _cloudinaryService.getWebImageBytes();
        final webImageName = _cloudinaryService.getWebImageName();
        
        if (webImageBytes != null && webImageName != null) {
          setState(() {
            _imageBytes[fieldKey] = webImageBytes;
            _formData[fieldKey] = 'web_image_${DateTime.now().millisecondsSinceEpoch}';
            
            // Create a dummy file for web compatibility
            _imageFiles[fieldKey] = File('web_file_${DateTime.now().millisecondsSinceEpoch}');
          });
          widget.onFormChanged(_formData);
        } else {
          // If no image was selected
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No image selected'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      } else {
        // If image picker returns null, it might be a permission issue
        // Let's try to handle permissions manually
        await _handleImagePickerWithPermissions(fieldKey);
      }
    } catch (e) {
      print('Error in _pickImage: $e');
      // If direct pick fails, try with permission handling
      await _handleImagePickerWithPermissions(fieldKey);
    }
  }

  Future<void> _handleImagePickerWithPermissions(String fieldKey) async {
    try {
      // Skip permission checking on web
      if (kIsWeb) {
        final File? imageFile = await _cloudinaryService.pickImageWithoutPermissionCheck();
        
        if (imageFile != null) {
          setState(() {
            _imageFiles[fieldKey] = imageFile;
            _formData[fieldKey] = imageFile.path;
            
            // For web, also store image bytes for preview
            if (kIsWeb) {
              _loadImageBytes(fieldKey, imageFile);
            }
          });
          widget.onFormChanged(_formData);
        } else {
          // For web, check if we have web image bytes
          final webImageBytes = _cloudinaryService.getWebImageBytes();
          final webImageName = _cloudinaryService.getWebImageName();
          
          if (webImageBytes != null && webImageName != null) {
            setState(() {
              _imageBytes[fieldKey] = webImageBytes;
              _formData[fieldKey] = 'web_image_${DateTime.now().millisecondsSinceEpoch}';
              
              // Create a dummy file for web compatibility
              _imageFiles[fieldKey] = File('web_file_${DateTime.now().millisecondsSinceEpoch}');
            });
            widget.onFormChanged(_formData);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('No image selected'),
                duration: Duration(seconds: 2),
              ),
            );
          }
        }
        return;
      }
      
      // Check and request permissions for mobile platforms
      PermissionStatus permission;
      if (defaultTargetPlatform == TargetPlatform.android) {
        // For Android 13+ (API 33+), use READ_MEDIA_IMAGES
        permission = await Permission.photos.status;
        if (permission.isDenied) {
          permission = await Permission.photos.request();
        }
        
        // Fallback to storage permission for older Android versions
        if (permission.isDenied) {
          permission = await Permission.storage.status;
          if (permission.isDenied) {
            permission = await Permission.storage.request();
          }
        }
      } else {
        permission = await Permission.photos.status;
        if (permission.isDenied) {
          permission = await Permission.photos.request();
        }
      }
      
      print('Final permission status: $permission');
      
      if (permission.isGranted) {
        final File? imageFile = await _cloudinaryService.pickImageWithoutPermissionCheck();
        
        if (imageFile != null) {
          setState(() {
            _imageFiles[fieldKey] = imageFile;
            _formData[fieldKey] = imageFile.path;
          });
          widget.onFormChanged(_formData);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No image selected'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      } else if (permission.isDenied) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Photo library permission is required to pick images'),
            duration: Duration(seconds: 3),
          ),
        );
      } else if (permission.isPermanentlyDenied) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Photo library permission is permanently denied. Please enable it in app settings.'),
            action: SnackBarAction(
              label: 'Settings',
              onPressed: () => openAppSettings(),
            ),
            duration: const Duration(seconds: 5),
          ),
        );
      } else if (permission.isRestricted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Photo library access is restricted on this device'),
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      print('Error in _handleImagePickerWithPermissions: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking image: $e')),
      );
    }
  }

  Future<void> _selectDateTime(FormFieldModel field) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _formData[field.key] != null
          ? DateTime.fromMillisecondsSinceEpoch(_formData[field.key])
          : DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    
    if (picked != null) {
      final TimeOfDay? time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );
      
      if (time != null) {
        final DateTime dateTime = DateTime(
          picked.year,
          picked.month,
          picked.day,
          time.hour,
          time.minute,
        );
        
        setState(() {
          _formData[field.key] = dateTime.millisecondsSinceEpoch;
        });
        widget.onFormChanged(_formData);
      }
    }
  }


  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      try {
        _showLoadingDialog('Submitting...');
        
        // Process form data with image uploads
        final processedData = await _processFormDataWithImages();
        
        final dataWithSystemFields = _addSystemFields(processedData);
        
        // Save to Firebase
        await FirebaseFormService.saveFormData(widget.collectionName, dataWithSystemFields);
        
        Navigator.of(context).pop(); // Close loading dialog
        
        widget.onFormSubmitted(dataWithSystemFields);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Form submitted successfully! Images uploaded to Cloudinary.')),
        );
      } catch (e) {
        Navigator.of(context).pop(); // Close loading dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error submitting form: $e')),
        );
      }
    }
  }

  void _showLoadingDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: 20),
            Text(message),
          ],
        ),
      ),
    );
  }

  Map<String, dynamic> _addSystemFields(Map<String, dynamic> formData) {
    final dataWithSystemFields = Map<String, dynamic>.from(formData);
    
    // Add system fields that are typically auto-generated
    final now = DateTime.now().millisecondsSinceEpoch;
    
    // Add ID if not present (for new items)
    if (!dataWithSystemFields.containsKey('id')) {
      dataWithSystemFields['id'] = 'temp_${now}'; // Temporary ID, should be replaced by backend
    }
    
    // Skip adding updatedAt and isActive for about_content collection
    if (widget.collectionName != 'about_content') {
      // Add timestamps
      dataWithSystemFields['updatedAt'] = now;
      if (!dataWithSystemFields.containsKey('createdAt')) {
        dataWithSystemFields['createdAt'] = now;
      }
      
      // Add isActive field (default to true for new items)
      if (!dataWithSystemFields.containsKey('isActive')) {
        dataWithSystemFields['isActive'] = true;
      }
    } else {
      // For about_content, only add createdAt if not present
      if (!dataWithSystemFields.containsKey('createdAt')) {
        dataWithSystemFields['createdAt'] = now;
      }
    }
    
    return dataWithSystemFields;
  }

  // Helper method to load image bytes for web preview
  Future<void> _loadImageBytes(String fieldKey, File imageFile) async {
    try {
      final bytes = await imageFile.readAsBytes();
      setState(() {
        _imageBytes[fieldKey] = bytes;
      });
    } catch (e) {
      print('Error loading image bytes: $e');
    }
  }

  // Helper method to build image preview (works for both web and mobile)
  Widget _buildImagePreview(String fieldKey) {
    if (kIsWeb && _imageBytes[fieldKey] != null) {
      // For web, use Image.memory with bytes
      return Image.memory(
        _imageBytes[fieldKey]!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _buildImagePlaceholder();
        },
      );
    } else if (_imageFiles[fieldKey] != null) {
      // For mobile, use Image.file
      return Image.file(
        _imageFiles[fieldKey]!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _buildImagePlaceholder();
        },
      );
    } else {
      return _buildImagePlaceholder();
    }
  }

  // Process form data with image uploads (handles both web and mobile)
  Future<Map<String, dynamic>> _processFormDataWithImages() async {
    final processedData = Map<String, dynamic>.from(_formData);
    
    // Upload images and replace file paths with URLs
    for (String fieldName in _imageFiles.keys) {
      final imageFile = _imageFiles[fieldName];
      if (imageFile != null) {
        try {
          if (kIsWeb && _imageBytes[fieldName] != null) {
            // For web, use the bytes directly
            final imageUrl = await _cloudinaryService.uploadWebImage(
              _imageBytes[fieldName]!,
              '${fieldName}_${DateTime.now().millisecondsSinceEpoch}.jpg',
              '${widget.collectionName}/$fieldName'
            );
            processedData[fieldName] = imageUrl;
          } else {
            // For mobile, use the file
            final imageUrl = await _cloudinaryService.uploadImage(imageFile, '${widget.collectionName}/$fieldName');
            processedData[fieldName] = imageUrl;
          }
        } catch (e) {
          print('Error uploading image for $fieldName: $e');
          // Keep the original value if upload fails
        }
      }
    }
    
    return processedData;
  }
}
