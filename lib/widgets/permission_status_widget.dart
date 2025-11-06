import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

class PermissionStatusWidget extends StatefulWidget {
  const PermissionStatusWidget({super.key});

  @override
  State<PermissionStatusWidget> createState() => _PermissionStatusWidgetState();
}

class _PermissionStatusWidgetState extends State<PermissionStatusWidget> {
  bool _cameraPermissionGranted = false;
  bool _photosPermissionGranted = false;
  bool _isChecking = true;

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    final cameraStatus = await Permission.camera.status;
    
    // For Android, check storage permission for photo library access
    // For iOS, check photos permission
    PermissionStatus photosStatus;
    if (defaultTargetPlatform == TargetPlatform.android) {
      photosStatus = await Permission.storage.status;
    } else {
      photosStatus = await Permission.photos.status;
    }
    
    setState(() {
      _cameraPermissionGranted = cameraStatus.isGranted;
      _photosPermissionGranted = photosStatus.isGranted;
      _isChecking = false;
    });
  }

  Future<void> _requestPermissions() async {
    setState(() {
      _isChecking = true;
    });

    // Request camera permission
    final cameraStatus = await Permission.camera.request();
    
    // Request photo library permission based on platform
    PermissionStatus photosStatus;
    if (defaultTargetPlatform == TargetPlatform.android) {
      photosStatus = await Permission.storage.request();
    } else {
      photosStatus = await Permission.photos.request();
    }
    
    // If permissions are permanently denied, show dialog to open settings
    if (cameraStatus.isPermanentlyDenied || photosStatus.isPermanentlyDenied) {
      if (mounted) {
        _showSettingsDialog();
      }
    }
    
    await _checkPermissions();
  }

  void _showSettingsDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Permissions Required'),
          content: const Text(
            'Some permissions are permanently denied. Please enable them in app settings to use the image picker.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                openAppSettings();
              },
              child: const Text('Open Settings'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isChecking) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              SizedBox(width: 12),
              Text('Checking permissions...'),
            ],
          ),
        ),
      );
    }

    final allGranted = _cameraPermissionGranted && _photosPermissionGranted;

    // Hide the card if all permissions are granted
    if (allGranted) {
      return const SizedBox.shrink();
    }

    return Card(
      elevation: 4,
      color: Colors.orange[50],
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.warning,
                  color: Colors.orange[600],
                ),
                const SizedBox(width: 8),
                Text(
                  'Permissions Required',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange[700],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildPermissionRow(
              'Camera',
              _cameraPermissionGranted,
              Icons.camera_alt,
            ),
            const SizedBox(height: 8),
            _buildPermissionRow(
              'Photo Library',
              _photosPermissionGranted,
              Icons.photo_library,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _requestPermissions,
                    icon: const Icon(Icons.settings),
                    label: const Text('Grant Permissions'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[600],
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _checkPermissions,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Refresh'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.blue[600],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPermissionRow(String title, bool granted, IconData icon) {
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: Colors.grey[600],
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(fontSize: 14),
        ),
        const Spacer(),
        Icon(
          granted ? Icons.check : Icons.close,
          color: granted ? Colors.green : Colors.red,
          size: 20,
        ),
      ],
    );
  }
}

