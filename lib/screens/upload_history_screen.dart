import 'package:flutter/material.dart';
import '../services/database_helper.dart';
import '../services/upload_service.dart';
import '../widgets/offline_indicator.dart';

class UploadHistoryScreen extends StatefulWidget {
  const UploadHistoryScreen({super.key});

  @override
  State<UploadHistoryScreen> createState() => _UploadHistoryScreenState();
}

class _UploadHistoryScreenState extends State<UploadHistoryScreen> {
  final DatabaseHelper _db = DatabaseHelper();
  final UploadService _uploadService = UploadService();
  List<Map<String, dynamic>> _uploads = [];
  String _uploadStatus = '';

  @override
  void initState() {
    super.initState();
    _loadUploads();
    _listenToUploadStatus();
  }

  void _listenToUploadStatus() {
    _uploadService.statusStream.listen((status) {
      setState(() {
        _uploadStatus = status;
      });
    });
  }

  Future<void> _loadUploads() async {
    final uploads = await _db.getAllUploads();
    setState(() {
      _uploads = uploads;
    });
  }

  String _getStatusIcon(String status, int retryCount) {
    if (status == 'completed') return '✓';
    if (retryCount > 0) return '⚠';
    return '⌛';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Upload History'),
      ),
      body: Column(
        children: [
          const OfflineIndicator(),
          if (_uploadStatus.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(8),
              color: Theme.of(context).colorScheme.primaryContainer,
              child: Row(
                children: [
                  const Icon(Icons.info_outline),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(_uploadStatus),
                  ),
                ],
              ),
            ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadUploads,
              child: _uploads.isEmpty
                  ? const Center(
                      child: Text('No uploads in queue'),
                    )
                  : ListView.builder(
                      itemCount: _uploads.length,
                      itemBuilder: (context, index) {
                        final upload = _uploads[index];
                        return ListTile(
                          leading: Text(
                            _getStatusIcon(
                              upload['status'],
                              upload['retry_count'],
                            ),
                            style: const TextStyle(fontSize: 24),
                          ),
                          title: Text('Project ${upload['project_id']}'),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Location: ${upload['lat']}, ${upload['lon']}',
                              ),
                              Text(
                                'Status: ${upload['status']} (${upload['retry_count']} retries)',
                              ),
                            ],
                          ),
                          trailing: upload['status'] != 'completed'
                              ? IconButton(
                                  icon: const Icon(Icons.refresh),
                                  onPressed: () {
                                    _uploadService.queueUpload(
                                      projectId: upload['project_id'],
                                      imagePath: upload['image_path'],
                                      lat: upload['lat'],
                                      lon: upload['lon'],
                                    );
                                  },
                                )
                              : null,
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}