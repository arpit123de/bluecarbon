import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../services/error_handler.dart';
import '../widgets/offline_indicator.dart';
import 'create_project_screen.dart';
import 'capture_upload_screen.dart';
import 'login_screen.dart';
import 'presentation_screen.dart';

class ProjectListScreen extends StatefulWidget {
  const ProjectListScreen({super.key});

  @override
  State<ProjectListScreen> createState() => _ProjectListScreenState();
}

class _ProjectListScreenState extends State<ProjectListScreen> {
  final ApiClient _apiClient = ApiClient();
  bool _isLoading = true;
  String? _error;
  List<Map<String, dynamic>> _projects = [];
  List<Map<String, dynamic>> _presentations = [
    {
      'id': '1',
      'title': 'BlueCarbon Introduction',
      'url': 'https://example.com/presentations/intro.pptx',
    },
    {
      'id': '2',
      'title': 'Project Guidelines',
      'url': 'https://example.com/presentations/guidelines.pptx',
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadProjects();
  }

  Future<void> _loadProjects() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final projects = await _apiClient.getProjects();
      setState(() {
        _projects = projects;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = ErrorHandler.handleApiError(e);
        _isLoading = false;
      });
      if (mounted) {
        ErrorHandler.showError(context, _error ?? 'Failed to load projects');
      }
    }
  }

  Future<void> _navigateToCreateProject() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CreateProjectScreen()),
    );

    if (result == true) {
      _loadProjects();
    }
  }

  Future<void> _handleLogout() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    await authService.logout();
    if (!mounted) return;
    
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final bool isAdmin = authService.currentUser?.role == 'admin';

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('BlueCarbon MRV'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Projects'),
              Tab(text: 'Presentations'),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: _handleLogout,
            ),
          ],
        ),
        body: TabBarView(
          children: [
            Column(
              children: [
                const OfflineIndicator(),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _loadProjects,
                    child: _buildProjectList(),
                  ),
                ),
              ],
            ),
            _buildPresentationList(),
          ],
        ),
        floatingActionButton: isAdmin ? FloatingActionButton(
          onPressed: _navigateToCreateProject,
          child: const Icon(Icons.add),
        ) : null,
      ),
    );
  }

  Widget _buildProjectList() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Error: $_error'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadProjects,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_projects.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('No projects yet'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _navigateToCreateProject,
              child: const Text('Create Project'),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: _projects.length,
      itemBuilder: (context, index) {
        final project = _projects[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ListTile(
            title: Text(project['name']),
            subtitle: Text('Created: ${DateTime.parse(project['created_at']).toLocal()}'),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CaptureUploadScreen(
                    projectId: project['id'],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildPresentationList() {
    return ListView.builder(
      itemCount: _presentations.length,
      itemBuilder: (context, index) {
        final presentation = _presentations[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ListTile(
            leading: const Icon(Icons.slideshow),
            title: Text(presentation['title']),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PresentationScreen(
                    presentationId: presentation['id'],
                    presentationTitle: presentation['title'],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
import '../widgets/offline_indicator.dart';
import 'create_project_screen.dart';
import 'capture_upload_screen.dart';
import 'login_screen.dart';

class ProjectListScreen extends StatefulWidget {
  const ProjectListScreen({super.key});

  @override
  State<ProjectListScreen> createState() => _ProjectListScreenState();
}

class _ProjectListScreenState extends State<ProjectListScreen> {
  final ApiClient _apiClient = ApiClient();
  bool _isLoading = true;
  String? _error;
  List<Map<String, dynamic>> _projects = [];
  List<Map<String, dynamic>> _presentations = [
    {
      'id': '1',
      'title': 'BlueCarbon Introduction',
      'url': 'https://example.com/presentations/intro.pptx',
    },
    {
      'id': '2',
      'title': 'Project Guidelines',
      'url': 'https://example.com/presentations/guidelines.pptx',
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadProjects();

  Future<void> _loadProjects() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final projects = await _apiClient.getProjects();
      setState(() {
        _projects = projects;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = ErrorHandler.handleApiError(e);
        _isLoading = false;
      });
      if (mounted) {
        ErrorHandler.showError(context, _error ?? 'Failed to load projects');
      }
    }
  }

  Future<void> _navigateToCreateProject() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CreateProjectScreen()),
    );

    if (result == true) {
      _loadProjects();
    }
  }

  Future<void> _handleLogout() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    await authService.logout();
    if (!mounted) return;
    
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final bool isAdmin = authService.currentUser?.role == 'admin';

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('BlueCarbon MRV'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Projects'),
              Tab(text: 'Presentations'),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: _handleLogout,
            ),
          ],
        ),
        body: TabBarView(
          children: [
            Column(
              children: [
                const OfflineIndicator(),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _loadProjects,
                    child: _buildProjectList(),
                  ),
                ),
              ],
            ),
            _buildPresentationList(),
          ],
        ),
      floatingActionButton: isAdmin ? FloatingActionButton(
        onPressed: _navigateToCreateProject,
        child: const Icon(Icons.add),
      ) : null,
    );
  }

  Widget _buildProjectList() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Error: $_error'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadProjects,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_projects.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('No projects yet'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _navigateToCreateProject,
              child: const Text('Create Project'),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: _projects.length,
      itemBuilder: (context, index) {
        final project = _projects[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ListTile(
            title: Text(project['name']),
            subtitle: Text('Created: ${DateTime.parse(project['created_at']).toLocal()}'),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CaptureUploadScreen(
                    projectId: project['id'],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}