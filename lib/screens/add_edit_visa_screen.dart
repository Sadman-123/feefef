import 'package:flutter/material.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import '../models/visa_processing.dart';
import '../services/realtime_database_service.dart';
import '../services/cloudinary_service.dart';

class AddEditVisaScreen extends StatefulWidget {
  final VisaProcessing? visa;

  const AddEditVisaScreen({super.key, this.visa});

  @override
  State<AddEditVisaScreen> createState() => _AddEditVisaScreenState();
}

class _AddEditVisaScreenState extends State<AddEditVisaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _visaNameController = TextEditingController();
  final _priceController = TextEditingController();
  final _visaTypeController = TextEditingController();
  final RealtimeDatabaseService _databaseService = RealtimeDatabaseService();
  final CloudinaryService _cloudinaryService = CloudinaryService();

  bool _isLoading = false;
  String _thumbnailUrl = '';
  File? _selectedThumbnailFile;
  final List<TextEditingController> _requirementControllers = [];

  @override
  void initState() {
    super.initState();
    if (widget.visa != null) {
      _thumbnailUrl = widget.visa!.thumbnailUrl;
      _visaNameController.text = widget.visa!.visaName;
      _priceController.text = widget.visa!.price.toString();
      _visaTypeController.text = widget.visa!.visaType;
      
      // Initialize requirement controllers
      if (widget.visa!.requirements.isNotEmpty) {
        for (String requirement in widget.visa!.requirements) {
          _requirementControllers.add(TextEditingController(text: requirement));
        }
      } else {
        // Add at least one empty requirement field
        _requirementControllers.add(TextEditingController());
      }
    } else {
      // Add one empty requirement field for new visa
      _requirementControllers.add(TextEditingController());
    }
  }

  @override
  void dispose() {
    _visaNameController.dispose();
    _priceController.dispose();
    _visaTypeController.dispose();
    for (var controller in _requirementControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.visa == null ? 'Add Visa Processing' : 'Edit Visa Processing'),
        backgroundColor: Colors.green[600],
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildThumbnailSection(),
              const SizedBox(height: 20),
              _buildVisaDetailsSection(),
              const SizedBox(height: 20),
              _buildRequirementsSection(),
              const SizedBox(height: 32),
              _buildSaveButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildThumbnailSection() {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [Colors.green[50]!, Colors.green[100]!],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.image, color: Colors.green[600], size: 24),
                const SizedBox(width: 8),
                const Text(
                  'Visa Thumbnail',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Center(
              child: Column(
                children: [
                  Container(
                    width: 150,
                    height: 100,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.green[300]!, width: 2),
                      color: Colors.white,
                    ),
                    child: _selectedThumbnailFile != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.file(
                              _selectedThumbnailFile!,
                              fit: BoxFit.cover,
                            ),
                          )
                        : _thumbnailUrl.isNotEmpty
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.network(
                                  _thumbnailUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Icon(
                                      Icons.airplane_ticket,
                                      size: 48,
                                      color: Colors.green[300],
                                    );
                                  },
                                ),
                              )
                            : Icon(
                                Icons.airplane_ticket,
                                size: 48,
                                color: Colors.green[300],
                              ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _pickThumbnail,
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Select Thumbnail'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green[600],
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVisaDetailsSection() {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [Colors.blue[50]!, Colors.blue[100]!],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.airplane_ticket, color: Colors.blue[600], size: 24),
                const SizedBox(width: 8),
                const Text(
                  'Visa Details',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _visaNameController,
              label: 'Visa Name',
              hint: 'Enter the name of the visa',
              icon: Icons.label,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter visa name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _visaTypeController,
              label: 'Visa Type',
              hint: 'e.g., Tourist, Business, Student, Work',
              icon: Icons.category,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter visa type';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _priceController,
              label: 'Price (Taka)',
              hint: 'Enter the visa processing price',
              icon: Icons.attach_money,
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter visa price';
                }
                final price = double.tryParse(value);
                if (price == null || price < 0) {
                  return 'Please enter a valid price';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRequirementsSection() {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [Colors.orange[50]!, Colors.orange[100]!],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.rule, color: Colors.orange[600], size: 24),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Visa Requirements',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...List.generate(_requirementControllers.length, (index) {
              return _buildRequirementField(index);
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildRequirementField(int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: Colors.orange[600],
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Text(
                '${index + 1}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextFormField(
              controller: _requirementControllers[index],
              decoration: InputDecoration(
                labelText: 'Requirement ${index + 1}',
                hintText: 'Enter requirement ${index + 1}...',
                prefixIcon: Icon(Icons.checklist, color: Colors.grey[600]),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.orange[600]!, width: 2),
                ),
                filled: true,
                fillColor: Colors.white,
                suffixIcon: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Plus icon to add new requirement (only on last field)
                    if (index == _requirementControllers.length - 1)
                      IconButton(
                        icon: Icon(Icons.add_circle, color: Colors.orange[600]),
                        onPressed: _addRequirement,
                        tooltip: 'Add another requirement',
                      ),
                    // Remove icon (only if more than one requirement)
                    if (_requirementControllers.length > 1)
                      IconButton(
                        icon: Icon(Icons.remove_circle, color: Colors.red[600]),
                        onPressed: () => _removeRequirement(index),
                        tooltip: 'Remove requirement',
                      ),
                  ],
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter requirement ${index + 1}';
                }
                return null;
              },
            ),
          ),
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
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: Colors.grey[600]),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.green[600]!, width: 2),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }

  Widget _buildSaveButton() {
    return ElevatedButton(
      onPressed: _isLoading ? null : _saveVisa,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.green[600],
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      child: Text(
        widget.visa == null ? 'Add Visa Processing' : 'Update Visa Processing',
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }

  void _addRequirement() {
    setState(() {
      _requirementControllers.add(TextEditingController());
    });
    // Focus on the new field after a short delay to allow the widget to build
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) {
        // Focus on the last text field
        FocusScope.of(context).requestFocus(FocusNode());
      }
    });
  }


  void _removeRequirement(int index) {
    if (_requirementControllers.length > 1) {
      setState(() {
        _requirementControllers[index].dispose();
        _requirementControllers.removeAt(index);
      });
    }
  }

  Future<void> _pickThumbnail() async {
    try {
      final source = await _showImageSourceDialog();
      if (source != null) {
        final file = await _cloudinaryService.pickImage(source: source);
        if (file != null) {
          setState(() {
            _selectedThumbnailFile = file;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error picking image: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<ImageSource?> _showImageSourceDialog() async {
    return await showDialog<ImageSource>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Select Image Source'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Camera'),
                subtitle: const Text('Take a new photo'),
                onTap: () => Navigator.of(context).pop(ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Gallery'),
                subtitle: const Text('Choose from gallery'),
                onTap: () => Navigator.of(context).pop(ImageSource.gallery),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _saveVisa() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      String thumbnailUrl = _thumbnailUrl;
      
      // Upload new thumbnail if selected
      if (_selectedThumbnailFile != null) {
        thumbnailUrl = await _cloudinaryService.uploadVisaThumbnail(_selectedThumbnailFile!);
      }

      // Collect requirements from controllers
      List<String> requirements = _requirementControllers
          .map((controller) => controller.text.trim())
          .where((text) => text.isNotEmpty)
          .toList();

      final now = DateTime.now();
      final visa = VisaProcessing(
        id: widget.visa?.id,
        thumbnailUrl: thumbnailUrl,
        visaName: _visaNameController.text.trim(),
        requirements: requirements,
        price: double.parse(_priceController.text.trim()),
        visaType: _visaTypeController.text.trim(),
        createdAt: widget.visa?.createdAt ?? now,
        updatedAt: now,
      );

      if (widget.visa == null) {
        await _databaseService.createVisaProcessing(visa);
      } else {
        await _databaseService.updateVisaProcessing(widget.visa!.id!, visa);
      }

      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving visa: $e'),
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