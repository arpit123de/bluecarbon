import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import 'package:webview_flutter/webview_flutter.dart';

class PresentationScreen extends StatefulWidget {
  final String presentationId;
  final String presentationTitle;

  const PresentationScreen({
    Key? key,
    required this.presentationId,
    required this.presentationTitle,
  }) : super(key: key);

  @override
  State<PresentationScreen> createState() => _PresentationScreenState();
}

class _PresentationScreenState extends State<PresentationScreen> {
  late WebViewController controller;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (url) {
            setState(() {
              isLoading = false;
            });
          },
        ),
      )
      ..loadRequest(
        Uri.parse(
          'https://view.officeapps.live.com/op/embed.aspx?src=YOUR_POWERPOINT_URL',
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final bool isAdmin = authService.currentUser?.role == 'admin';

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.presentationTitle),
        actions: [
          if (isAdmin)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                // Handle edit presentation
              },
            ),
          IconButton(
            icon: const Icon(Icons.download),
            onPressed: () {
              // Handle download presentation
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: controller),
          if (isLoading)
            const Center(
              child: CircularProgressIndicator(),
            ),
        ],
      ),
    );
  }
}