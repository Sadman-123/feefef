import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:io';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/foundation.dart';
import '../models/destination.dart';
import '../services/crud_service.dart';
import '../services/cloudinary_service.dart';

class AddEditDestinationScreen extends StatefulWidget {
  final Destination? destination;

  const AddEditDestinationScreen({super.key, this.destination});

  @override
  State<AddEditDestinationScreen> createState() => _AddEditDestinationScreenState();
}

class _AddEditDestinationScreenState extends State<AddEditDestinationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _fullDescriptionController = TextEditingController();
  final _durationController = TextEditingController();
  final _priceController = TextEditingController();
  final _ratingController = TextEditingController();
  final _highlightController = TextEditingController();
  
  List<String> _highlights = [];
  List<String> _images = [];
  bool _isActive = true;
  bool _isLoading = false;
  final CloudinaryService _cloudinaryService = CloudinaryService();

  @override
  void initState() {
    super.initState();
    if (widget.destination != null) {
      _populateFields();
    }
  }

  void _populateFields() {
    final destination = widget.destination!;
    _nameController.text = destination.name;
    _locationController.text = destination.location;
    _images = List.from(destination.images);
    _descriptionController.text = destination.description;
    _fullDescriptionController.text = destination.fullDescription;
    _durationController.text = destination.duration;
    _priceController.text = destination.price;
    _ratingController.text = destination.rating.toString();
    _highlights = List.from(destination.highlights);
    _isActive = destination.isActive;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    _fullDescriptionController.dispose();
    _durationController.dispose();
    _priceController.dispose();
    _ratingController.dispose();
    _highlightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          widget.destination == null ? 'Add Destination' : 'Edit Destination',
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
          if (widget.destination != null)
            IconButton(
              onPressed: _isLoading ? null : _deleteDestination,
              icon: const Icon(Icons.delete),
              tooltip: 'Delete Destination',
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
                    controller: _nameController,
                    label: 'Destination Name',
                    hint: 'e.g., Bali Paradise',
                    icon: Icons.location_on,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter destination name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _locationController,
                    label: 'Location',
                    hint: 'e.g., Bali, Indonesia',
                    icon: Icons.place,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter location';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _priceController,
                    label: 'Price',
                    hint: 'e.g., \$299 per person',
                    icon: Icons.attach_money,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter price';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _durationController,
                    label: 'Duration',
                    hint: 'e.g., 7 days / 6 nights',
                    icon: Icons.schedule,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter duration';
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
                color: Colors.orange,
                children: [
                  _buildTextField(
                    controller: _ratingController,
                    label: 'Rating (1-5)',
                    hint: 'e.g., 4.5',
                    icon: Icons.star_rate,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                    ],
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter rating';
                      }
                      final rating = double.tryParse(value);
                      if (rating == null || rating < 1 || rating > 5) {
                        return 'Please enter a rating between 1 and 5';
                      }
                      return null;
                    },
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Images Card
              _buildCard(
                title: 'Images',
                icon: Icons.photo_library,
                color: Colors.purple,
                children: [
                  // Images Grid
                  if (_images.isNotEmpty)
                    Container(
                      height: 200,
                      child: GridView.builder(
                        scrollDirection: Axis.horizontal,
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 1,
                          mainAxisSpacing: 8,
                          childAspectRatio: 1,
                        ),
                        itemCount: _images.length,
                        itemBuilder: (context, index) {
                          return Stack(
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.grey.withValues(alpha: 0.3),
                                    width: 2,
                                  ),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Image.network(
                                    _images[index],
                                    fit: BoxFit.cover,
                                    width: 200,
                                    height: 200,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Container(
                                        width: 200,
                                        height: 200,
                                        color: Colors.grey[200],
                                        child: Icon(
                                          Icons.broken_image,
                                          size: 48,
                                          color: Colors.grey[400],
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 8,
                                right: 8,
                                child: GestureDetector(
                                  onTap: () => _removeImage(index),
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: Colors.red,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(
                                      Icons.close,
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  
                  if (_images.isEmpty)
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
                      child: _buildImagePlaceholder(),
                    ),
                  
                  const SizedBox(height: 16),
                  
                  // Pick Image Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _pickImage,
                      icon: const Icon(Icons.add_photo_alternate, size: 20),
                      label: const Text(
                        'Add Images from Gallery',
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
                    'Images will be automatically uploaded to Cloudinary',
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
                color: Colors.teal,
                children: [
                  _buildTextField(
                    controller: _descriptionController,
                    label: 'Short Description',
                    hint: 'Brief description of the destination...',
                    icon: Icons.notes,
                    maxLines: 3,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter description';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _fullDescriptionController,
                    label: 'Full Description',
                    hint: 'Detailed description of the destination...',
                    icon: Icons.article,
                    maxLines: 5,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter full description';
                      }
                      return null;
                    },
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Highlights Card
              _buildCard(
                title: 'Highlights',
                icon: Icons.highlight,
                color: Colors.green,
                children: [
                  // Add highlight input
                  Row(
                    children: [
                      Expanded(
                        child: _buildTextField(
                          controller: _highlightController,
                          label: 'Add Highlight',
                          hint: 'e.g., Beautiful beaches',
                          icon: Icons.add,
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton.icon(
                        onPressed: _addHighlight,
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Add'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        ),
                      ),
                    ],
                  ),
                  
                  if (_highlights.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 16),
                    ..._highlights.asMap().entries.map((entry) {
                      int index = entry.key;
                      String highlight = entry.value;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.green.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Colors.green.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.star,
                              color: Colors.green[700],
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                highlight,
                                style: TextStyle(
                                  color: Colors.grey[800],
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () => _removeHighlight(index),
                              icon: const Icon(Icons.remove_circle_outline, size: 18),
                              color: Colors.red,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ],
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
                    subtitle: const Text('Make this destination visible to customers'),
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
                  onPressed: _isLoading ? null : _saveDestination,
                  icon: const Icon(Icons.check),
                  label: const Text('Save & Publish'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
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
      onChanged: (value) {
        if (label == 'Image URL') {
          setState(() {}); // Refresh to show/hide image preview
        }
      },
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
          borderSide: const BorderSide(color: Colors.green, width: 2),
        ),
        filled: true,
        fillColor: Colors.grey.withValues(alpha: 0.05),
      ),
    );
  }

  void _addHighlight() {
    final highlight = _highlightController.text.trim();
    if (highlight.isNotEmpty) {
      setState(() {
        _highlights.add(highlight);
        _highlightController.clear();
      });
    }
  }

  void _removeHighlight(int index) {
    setState(() {
      _highlights.removeAt(index);
    });
  }

  Future<void> _saveDestination() async {
    if (!_formKey.currentState!.validate()) return;
    if (_highlights.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add at least one highlight'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final destination = Destination(
        id: widget.destination?.id ?? '',
        name: _nameController.text.trim(),
        location: _locationController.text.trim(),
        images: _images,
        description: _descriptionController.text.trim(),
        fullDescription: _fullDescriptionController.text.trim(),
        highlights: _highlights,
        duration: _durationController.text.trim(),
        price: _priceController.text.trim(),
        rating: double.parse(_ratingController.text),
        isActive: _isActive,
        createdAt: widget.destination?.createdAt ?? DateTime.now().millisecondsSinceEpoch,
        updatedAt: DateTime.now().millisecondsSinceEpoch,
      );

      if (widget.destination == null) {
        await CrudService.createDestination(destination);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_images.isNotEmpty 
                  ? 'Destination created successfully! ${_images.length} image${_images.length == 1 ? '' : 's'} uploaded to Cloudinary.'
                  : 'Destination created successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        await CrudService.updateDestination(destination.id, destination);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_images.isNotEmpty 
                  ? 'Destination updated successfully! ${_images.length} image${_images.length == 1 ? '' : 's'} uploaded to Cloudinary.'
                  : 'Destination updated successfully!'),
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
            content: Text('Error saving destination: $e'),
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


  Future<void> _deleteDestination() async {
    if (widget.destination == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Destination'),
        content: Text('Are you sure you want to delete "${widget.destination!.name}"? This action cannot be undone.'),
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
        await CrudService.deleteDestination(widget.destination!.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${widget.destination!.name} deleted successfully'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error deleting destination: $e'),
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
        // Upload image to Cloudinary and add to list
        final imageUrl = await _cloudinaryService.uploadImage(imageFile, 'destinations');
        setState(() {
          _images.add(imageUrl);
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

  void _removeImage(int index) {
    setState(() {
      _images.removeAt(index);
    });
  }

  Future<void> _handleImagePickerWithPermissions() async {
    try {
      // Check and request permissions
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
          // Upload image to Cloudinary and add to list
          final imageUrl = await _cloudinaryService.uploadImage(imageFile, 'destinations');
          setState(() {
            _images.add(imageUrl);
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
