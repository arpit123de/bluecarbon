import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/connectivity_service.dart';

class OfflineIndicator extends StatelessWidget {
  const OfflineIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ConnectivityService>(
      builder: (context, connectivity, child) {
        if (connectivity.isOnline) return const SizedBox.shrink();

        return Container(
          width: double.infinity,
          color: Colors.red.shade100,
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          child: Row(
            children: [
              Icon(
                Icons.cloud_off,
                color: Colors.red.shade900,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'You are offline. Changes will be synced when you\'re back online.',
                  style: TextStyle(
                    color: Colors.red.shade900,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}