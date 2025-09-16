import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../services/database_helper.dart';
import '../services/api_client.dart';

class UploadService {
  static final UploadService _instance = UploadService._internal();
  factory UploadService() => _instance;

  UploadService._internal() {
    _initService();
  }

  final DatabaseHelper _db = DatabaseHelper();
  final ApiClient _apiClient = ApiClient();
  final Connectivity _connectivity = Connectivity();
  Timer? _uploadTimer;
  bool _isUploading = false;
  StreamController<String> _statusController = StreamController<String>.broadcast();

  Stream<String> get statusStream => _statusController.stream;

  void _initService() {
    // Listen to connectivity changes
    _connectivity.onConnectivityChanged.listen((result) {
      if (result != ConnectivityResult.none) {
        _processQueue();
      }
    });

    // Start periodic upload attempts
    _uploadTimer = Timer.periodic(const Duration(minutes: 1), (timer) {
      _processQueue();
    });
  }

  Future<void> _processQueue() async {
    if (_isUploading) return;

    try {
      _isUploading = true;
      final connectivityResult = await _connectivity.checkConnectivity();
      
      if (connectivityResult == ConnectivityResult.none) {
        _statusController.add('Waiting for network connection...');
        return;
      }

      final pendingUploads = await _db.getPendingUploads();
      
      if (pendingUploads.isEmpty) {
        _statusController.add('No pending uploads');
        return;
      }

      _statusController.add('Processing ${pendingUploads.length} pending uploads...');

      for (final upload in pendingUploads) {
        try {
          await _apiClient.uploadImage(
            upload['project_id'],
            upload['image_path'],
            upload['lat'],
            upload['lon'],
          );

          await _db.markUploadComplete(upload['id']);
          _statusController.add('Successfully uploaded image for project ${upload['project_id']}');
        } catch (e) {
          await _db.incrementRetryCount(upload['id']);
          _statusController.add('Failed to upload: $e');
        }
      }
    } finally {
      _isUploading = false;
    }
  }

  Future<void> queueUpload({
    required int projectId,
    required String imagePath,
    required double lat,
    required double lon,
  }) async {
    await _db.insertPendingUpload(
      projectId: projectId,
      imagePath: imagePath,
      lat: lat,
      lon: lon,
    );
    
    _processQueue(); // Try to upload immediately
  }

  void dispose() {
    _uploadTimer?.cancel();
    _statusController.close();
  }
}