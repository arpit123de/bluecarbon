import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/api_client.dart';
import '../services/error_handler.dart';
import '../services/upload_service.dart';
import '../widgets/offline_indicator.dart';
import 'upload_history_screen.dart';

class CaptureUploadScreen extends StatefulWidget {
  final int projectId;

  const CaptureUploadScreen({super.key, required this.projectId});

  @override
  State<CaptureUploadScreen> createState() => _CaptureUploadScreenState();
}

class _CaptureUploadScreenState extends State<CaptureUploadScreen> {
  File? _imageFile;
  Position? _currentPosition;
  bool _isUploading = false;
  final ApiClient _apiClient = ApiClient();

  Future<void> _requestPermissions() async {
    await Permission.camera.request();
    await Permission.location.request();
  }

  Future<void> _getLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      setState(() {
        _currentPosition = position;
      });
    } catch (e) {
      ErrorHandler.showError(context, 'Error getting location: ${e.toString()}');
    }
  }

  Future<void> _takePhoto() async {
    final ImagePicker picker = ImagePicker();
    try {
      final XFile? photo = await picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1920,
        maxHeight: 1080,
        imageQuality: 85,
      );
      if (photo != null) {
        setState(() {
          _imageFile = File(photo.path);
        });
        await _getLocation();
      }
    } catch (e) {
      ErrorHandler.showError(context, 'Error capturing image: ${e.toString()}');
    }
  }

  Future<void> _uploadImage() async {
    if (_imageFile == null || _currentPosition == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please capture an image with location first')),
      );
      return;
    }

    setState(() {
      _isUploading = true;
    });

    try {
      await UploadService().queueUpload(
        projectId: widget.projectId,
        imagePath: _imageFile!.path,
        lat: _currentPosition!.latitude,
        lon: _currentPosition!.longitude,
      );

      if (mounted) {
        ErrorHandler.showSuccess(context, 'Image queued for upload');
        setState(() {
          _imageFile = null;
          _currentPosition = null;
        });
      }
    } catch (e) {
      if (mounted) {
        ErrorHandler.showError(context, ErrorHandler.handleApiError(e));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _requestPermissions();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Capture & Upload'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const UploadHistoryScreen(),
                ),
              );
            },
            tooltip: 'Upload History',
          ),
        ],
      ),
      body: Column(
        children: [
          const OfflineIndicator(),
          Expanded(
            child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_imageFile != null) ...[
              Expanded(
                child: Image.file(_imageFile!),
              ),
              const SizedBox(height: 16),
              if (_currentPosition != null)
                Text(
                  'Location: ${_currentPosition!.latitude}, ${_currentPosition!.longitude}',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _isUploading ? null : _uploadImage,
                child: _isUploading
                    ? const CircularProgressIndicator()
                    : const Text('Upload Image'),
              ),
            ],
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _isUploading ? null : _takePhoto,
              icon: const Icon(Icons.camera_alt),
              label: const Text('Take Photo'),
            ),
          ],
        ),
            ),
          ),
        ],
      ),
    );
  }
}