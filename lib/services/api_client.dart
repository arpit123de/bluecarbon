import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiClient {
  static const String baseUrl = 'http://localhost:8000'; // Change for production

  // Get all projects
  Future<List<Map<String, dynamic>>> getProjects() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/projects'));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Failed to fetch projects: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // Create a new project
  Future<Map<String, dynamic>> createProject(String name, String polygonData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/projects'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'name': name,
          'polygon_geojson': polygonData,
        }),
      );

      if (response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Failed to create project: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // Upload image to project
  Future<Map<String, dynamic>> uploadImage(
    int projectId,
    String imagePath,
    double lat,
    double lon,
  ) async {
    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/projects/$projectId/uploads'),
      );

      request.files.add(
        await http.MultipartFile.fromPath('image', imagePath),
      );

      request.fields.addAll({
        'gps_lat': lat.toString(),
        'gps_lon': lon.toString(),
        'timestamp': DateTime.now().toIso8601String(),
      });

      var response = await request.send();
      var responseData = await response.stream.bytesToString();

      if (response.statusCode == 201) {
        return jsonDecode(responseData);
      } else {
        throw Exception('Failed to upload image: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
}