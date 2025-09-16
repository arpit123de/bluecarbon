import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

class AuthService extends ChangeNotifier {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;

  AuthService._internal();

  static const String baseUrl = 'http://localhost:8000'; // Update for production
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';

  User? _currentUser;
  User? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final userJson = prefs.getString(userKey);
    if (userJson != null) {
      _currentUser = User.fromJson(jsonDecode(userJson));
      notifyListeners();
    }
  }

  // Mock credentials for testing
  final Map<String, Map<String, String>> _mockUsers = {
    'admin': {'password': 'admin123', 'role': 'admin', 'token': 'mock-admin-token'},
    'user': {'password': 'user123', 'role': 'user', 'token': 'mock-user-token'},
  };

  Future<bool> login(String username, String password, String role) async {
    try {
      // Mock authentication logic
      await Future.delayed(const Duration(seconds: 1)); // Simulate network delay
      
      if (_mockUsers.containsKey(username) &&
          _mockUsers[username]!['password'] == password &&
          _mockUsers[username]!['role'] == role) {
        
        _currentUser = User(
          id: '1',
          username: username,
          role: role,
          token: _mockUsers[username]!['token']!,
        );
        
        // Save user data
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(userKey, jsonEncode(_currentUser!.toJson()));
        await prefs.setString(tokenKey, _currentUser!.token);
        
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      print('Login error: $e');
      return false;
    }
  }

  Future<void> logout() async {
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(tokenKey);
    await prefs.remove(userKey);
    notifyListeners();
  }

  String? getToken() {
    return _currentUser?.token;
  }
}