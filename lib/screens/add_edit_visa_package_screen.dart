import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:io';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/foundation.dart';
import '../models/visa_package.dart';
import '../services/crud_service.dart';
import '../services/cloudinary_service.dart';
import '../widgets/tabbed_requirements_widget.dart';

class AddEditVisaPackageScreen extends StatefulWidget {
  final VisaPackage? package;

  const AddEditVisaPackageScreen({super.key, this.package});

  @override
  State<AddEditVisaPackageScreen> createState() => _AddEditVisaPackageScreenState();
}

class _AddEditVisaPackageScreenState extends State<AddEditVisaPackageScreen> {
  final _formKey = GlobalKey<FormState>();
  final _visaNameController = TextEditingController();
  final _visaTypeController = TextEditingController();
  final _priceController = TextEditingController();
  final _imageController = TextEditingController();
  final _processingTimeController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _requirementController = TextEditingController();
  
  List<String> _requirements = [];
  Map<String, List<String>> _categorizedRequirements = {};
  bool _isActive = true;
  bool _isLoading = false;
  File? _selectedImage;
  final CloudinaryService _cloudinaryService = CloudinaryService();

  @override
  void initState() {
    super.initState();
    if (widget.package != null) {
      _populateFields();
    }
  }

  void _populateFields() {
    final package = widget.package!;
    _visaNameController.text = package.visaName;
    _visaTypeController.text = package.visaType;
    _priceController.text = package.price.toString();
    _imageController.text = package.image;
    _processingTimeController.text = package.processingTime;
    _descriptionController.text = package.description;
    _requirements = List.from(package.requirements);
    _categorizedRequirements = Map<String, List<String>>.from(package.categorizedRequirements);
    _isActive = package.isActive;
  }

  @override
  void dispose() {
    _visaNameController.dispose();
    _visaTypeController.dispose();
    _priceController.dispose();
    _imageController.dispose();
    _processingTimeController.dispose();
    _descriptionController.dispose();
    _requirementController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          widget.package == null ? 'Add Visa Package' : 'Edit Visa Package',
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.grey[800],
        centerTitle: true,
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        actions: [
          if (widget.package != null)
            IconButton(
              onPressed: _isLoading ? null : _deletePackage,
              icon: const Icon(Icons.delete),
              tooltip: 'Delete Package',
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Basic Information Card
              _buildCard(
                title: 'Basic Information',
                icon: Icons.info_outline,
                color: Colors.blue,
                children: [
                  _buildTextField(
                    controller: _visaNameController,
                    label: 'Visa Name',
                    hint: 'e.g., Tourist Visa',
                    icon: Icons.airplane_ticket,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter visa name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _visaTypeController,
                    label: 'Visa Type',
                    hint: 'e.g., Single Entry, Multiple Entry',
                    icon: Icons.category,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter visa type';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _priceController,
                    label: 'Price (USD)',
                    hint: 'e.g., 150',
                    icon: Icons.attach_money,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter price';
                      }
                      if (double.tryParse(value) == null) {
                        return 'Please enter a valid price';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _processingTimeController,
                    label: 'Processing Time',
                    hint: 'e.g., 5-7 business days',
                    icon: Icons.schedule,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter processing time';
                      }
                      return null;
                    },
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Image Card
              _buildCard(
                title: 'Image',
                icon: Icons.image,
                color: Colors.purple,
                children: [
                  // Image Preview
                  Container(
                    height: 200,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Colors.grey.withValues(alpha: 0.3),
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.grey.withValues(alpha: 0.05),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: _selectedImage != null
                          ? Image.file(
                              _selectedImage!,
                              fit: BoxFit.cover,
                            )
                          : _imageController.text.isNotEmpty
                              ? Image.network(
                                  _imageController.text,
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
                      onPressed: _pickImage,
                      icon: const Icon(Icons.camera_alt, size: 20),
                      label: const Text(
                        'Pick Image from Gallery',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.purple,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 8),
                  
                  // Info text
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
              ),

              const SizedBox(height: 16),

              // Description Card
              _buildCard(
                title: 'Description',
                icon: Icons.description,
                color: Colors.purple,
                children: [
                  _buildTextField(
                    controller: _descriptionController,
                    label: 'Description',
                    hint: 'Describe the visa package...',
                    icon: Icons.notes,
                    maxLines: 4,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter description';
                      }
                      return null;
                    },
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Requirements Card
              _buildCard(
                title: 'Requirements',
                icon: Icons.list_alt,
                color: Colors.orange,
                children: [
                  TabbedRequirementsWidget(
                    categorizedRequirements: _categorizedRequirements,
                    onRequirementsChanged: (updatedRequirements) {
                      setState(() {
                        _categorizedRequirements = updatedRequirements;
                      });
                    },
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Status Card
              _buildCard(
                title: 'Status',
                icon: Icons.toggle_on,
                color: Colors.green,
                children: [
                  SwitchListTile(
                    title: const Text('Active'),
                    subtitle: const Text('Make this package visible to customers'),
                    value: _isActive,
                    onChanged: (value) {
                      setState(() {
                        _isActive = value;
                      });
                    },
                    activeColor: Colors.green,
                    contentPadding: EdgeInsets.zero,
                  ),
                ],
              ),

              const SizedBox(height: 32),

              // Action Buttons
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _savePackage,
                  icon: const Icon(Icons.check),
                  label: const Text('Save & Publish'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCard({
    required String title,
    required IconData icon,
    required Color color,
    required List<Widget> children,
  }) {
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
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.grey[800],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    int maxLines = 1,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.teal, width: 2),
        ),
        filled: true,
        fillColor: Colors.grey.withValues(alpha: 0.05),
      ),
    );
  }


  Future<void> _savePackage() async {
    if (!_formKey.currentState!.validate()) return;
    
    // Check if at least one category has requirements
    bool hasAnyRequirements = _categorizedRequirements.values.any((reqs) => reqs.isNotEmpty);
    if (!hasAnyRequirements) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add at least one requirement in any category'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      String imageUrl = _imageController.text.trim();
      
      // Upload image if a new one was selected
      if (_selectedImage != null) {
        imageUrl = await _cloudinaryService.uploadImage(_selectedImage!, 'visa_packages');
      }

      final package = VisaPackage(
        id: widget.package?.id ?? '',
        visaName: _visaNameController.text.trim(),
        visaType: _visaTypeController.text.trim(),
        price: double.parse(_priceController.text),
        image: imageUrl,
        processingTime: _processingTimeController.text.trim(),
        requirements: _requirements,
        categorizedRequirements: _categorizedRequirements,
        description: _descriptionController.text.trim(),
        isActive: _isActive,
        createdAt: widget.package?.createdAt ?? DateTime.now().millisecondsSinceEpoch,
        updatedAt: DateTime.now().millisecondsSinceEpoch,
      );

      if (widget.package == null) {
        await CrudService.createVisaPackage(package);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_selectedImage != null 
                  ? 'Visa package created successfully! Image uploaded to Cloudinary.'
                  : 'Visa package created successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        await CrudService.updateVisaPackage(package.id, package);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_selectedImage != null 
                  ? 'Visa package updated successfully! Image uploaded to Cloudinary.'
                  : 'Visa package updated successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving package: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }


  Future<void> _deletePackage() async {
    if (widget.package == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Visa Package'),
        content: Text('Are you sure you want to delete "${widget.package!.visaName}"? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() {
        _isLoading = true;
      });

      try {
        await CrudService.deleteVisaPackage(widget.package!.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${widget.package!.visaName} deleted successfully'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error deleting package: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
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

  Future<void> _pickImage() async {
    try {
      // Try to pick image directly first
      final File? imageFile = await _cloudinaryService.pickImageWithoutPermissionCheck();
      
      if (imageFile != null) {
        setState(() {
          _selectedImage = imageFile;
        });
      } else {
        // If image picker returns null, it might be a permission issue
        // Let's try to handle permissions manually
        await _handleImagePickerWithPermissions();
      }
    } catch (e) {
      print('Error in _pickImage: $e');
      // If direct pick fails, try with permission handling
      await _handleImagePickerWithPermissions();
    }
  }

  Future<void> _handleImagePickerWithPermissions() async {
    try {
      // Skip permission checking on web
      if (kIsWeb) {
        final File? imageFile = await _cloudinaryService.pickImageWithoutPermissionCheck();
        
        if (imageFile != null) {
          setState(() {
            _selectedImage = imageFile;
          });
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No image selected'),
              duration: Duration(seconds: 2),
            ),
          );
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
            _selectedImage = imageFile;
          });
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
}
