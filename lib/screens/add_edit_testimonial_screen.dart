import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:io';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/foundation.dart';
import '../models/testimonial.dart';
import '../services/crud_service.dart';
import '../services/cloudinary_service.dart';

class AddEditTestimonialScreen extends StatefulWidget {
  final Testimonial? testimonial;

  const AddEditTestimonialScreen({super.key, this.testimonial});

  @override
  State<AddEditTestimonialScreen> createState() => _AddEditTestimonialScreenState();
}

class _AddEditTestimonialScreenState extends State<AddEditTestimonialScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _locationController = TextEditingController();
  final _imageController = TextEditingController();
  final _textController = TextEditingController();
  final _tripController = TextEditingController();
  final _ratingController = TextEditingController();
  
  bool _isActive = true;
  bool _isLoading = false;
  File? _selectedImage;
  final CloudinaryService _cloudinaryService = CloudinaryService();

  @override
  void initState() {
    super.initState();
    if (widget.testimonial != null) {
      _nameController.text = widget.testimonial!.name;
      _locationController.text = widget.testimonial!.location;
      _imageController.text = widget.testimonial!.image;
      _textController.text = widget.testimonial!.text;
      _tripController.text = widget.testimonial!.trip;
      _ratingController.text = widget.testimonial!.rating.toString();
      _isActive = widget.testimonial!.isActive;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _imageController.dispose();
    _textController.dispose();
    _tripController.dispose();
    _ratingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          widget.testimonial == null ? 'Add Testimonial' : 'Edit Testimonial',
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.indigo,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            )
          else
            TextButton(
              onPressed: _saveTestimonial,
              child: const Text(
                'Save',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Basic Information Card
              _buildCard(
                title: 'Basic Information',
                icon: Icons.person,
                color: Colors.blue,
                children: [
                  _buildTextField(
                    controller: _nameController,
                    label: 'Customer Name',
                    hint: 'e.g., John Doe',
                    icon: Icons.person_outline,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter customer name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _locationController,
                    label: 'Location',
                    hint: 'e.g., New York, USA',
                    icon: Icons.location_on_outlined,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter location';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _tripController,
                    label: 'Trip/Destination',
                    hint: 'e.g., Paris Adventure',
                    icon: Icons.flight_takeoff,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter trip/destination';
                      }
                      return null;
                    },
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Rating Card
              _buildCard(
                title: 'Rating',
                icon: Icons.star,
                color: Colors.amber,
                children: [
                  _buildTextField(
                    controller: _ratingController,
                    label: 'Rating (1-5)',
                    hint: 'e.g., 4.5',
                    icon: Icons.star_outline,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^[1-5](\.\d{0,1})?$')),
                    ],
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter rating';
                      }
                      final rating = double.tryParse(value);
                      if (rating == null || rating < 1 || rating > 5) {
                        return 'Rating must be between 1 and 5';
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

              // Testimonial Text Card
              _buildCard(
                title: 'Testimonial',
                icon: Icons.rate_review,
                color: Colors.green,
                children: [
                  _buildTextField(
                    controller: _textController,
                    label: 'Testimonial Text',
                    hint: 'Write the customer testimonial here...',
                    icon: Icons.message_outlined,
                    maxLines: 5,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter testimonial text';
                      }
                      if (value.length < 10) {
                        return 'Testimonial must be at least 10 characters';
                      }
                      return null;
                    },
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Status Card
              _buildCard(
                title: 'Status',
                icon: Icons.toggle_on,
                color: Colors.orange,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.visibility,
                        color: Colors.grey[600],
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Active',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Spacer(),
                      Switch(
                        value: _isActive,
                        onChanged: (value) {
                          setState(() {
                            _isActive = value;
                          });
                        },
                        activeColor: Colors.green,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _isActive
                        ? 'This testimonial will be visible to customers'
                        : 'This testimonial will be hidden from customers',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 32),

              // Save Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveTestimonial,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Text(
                          widget.testimonial == null ? 'Create Testimonial' : 'Update Testimonial',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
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
      child: Padding(
        padding: const EdgeInsets.all(20),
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
                  child: Icon(
                    icon,
                    color: color,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...children,
          ],
        ),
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
        prefixIcon: Icon(icon, color: Colors.grey[600]),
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
          borderSide: const BorderSide(color: Colors.indigo, width: 2),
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
      ),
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

  Future<void> _saveTestimonial() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      String imageUrl = _imageController.text.trim();
      
      // Upload image if a new one was selected
      if (_selectedImage != null) {
        imageUrl = await _cloudinaryService.uploadImage(_selectedImage!, 'testimonials');
      }

      final testimonial = Testimonial(
        id: widget.testimonial?.id ?? '',
        name: _nameController.text.trim(),
        location: _locationController.text.trim(),
        rating: double.parse(_ratingController.text),
        text: _textController.text.trim(),
        image: imageUrl,
        trip: _tripController.text.trim(),
        isActive: _isActive,
        createdAt: widget.testimonial?.createdAt ?? DateTime.now().millisecondsSinceEpoch,
        updatedAt: DateTime.now().millisecondsSinceEpoch,
      );

      if (widget.testimonial == null) {
        await CrudService.createTestimonial(testimonial);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_selectedImage != null 
                  ? 'Testimonial created successfully! Image uploaded to Cloudinary.'
                  : 'Testimonial created successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        await CrudService.updateTestimonial(testimonial.id, testimonial);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_selectedImage != null 
                  ? 'Testimonial updated successfully! Image uploaded to Cloudinary.'
                  : 'Testimonial updated successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      print('Error saving testimonial: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save testimonial: $e'),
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
