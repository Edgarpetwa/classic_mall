import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String _baseUrl = 'http://192.168.1.113:4000';
  static const String _tokenKey = 'auth_token';
  static const String _emailKey = 'auth_email';
  static const String _nameKey = 'auth_name';
  static const String _roleKey = 'auth_role';

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey) != null;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_emailKey);
    await prefs.remove(_nameKey);
    await prefs.remove(_roleKey);
  }

  Future<Map<String, dynamic>> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString(_emailKey);
    final name = prefs.getString(_nameKey);
    final role = prefs.getString(_roleKey);
    if (email == null) {
      return {};
    }
    return {
      'email': email,
      'name': name,
      'role': role,
    };
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    final url = Uri.parse('$_baseUrl/api/login');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, data['token'] as String);
      final user = data['user'] as Map<String, dynamic>;
      await prefs.setString(_emailKey, user['email'] as String);
      await prefs.setString(_nameKey, user['name'] as String);
      await prefs.setString(_roleKey, user['role'] as String);
      return;
    }

    final message = () {
      try {
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        return decoded['error']?.toString() ?? 'Login failed';
      } catch (_) {
        return 'Login failed';
      }
    }();

    throw Exception(message);
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final url = Uri.parse('$_baseUrl/api/register');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'name': name, 'email': email, 'password': password}),
    );

    if (response.statusCode == 201) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, data['token'] as String);
      final user = data['user'] as Map<String, dynamic>;
      await prefs.setString(_emailKey, user['email'] as String);
      await prefs.setString(_nameKey, user['name'] as String);
      await prefs.setString(_roleKey, user['role'] as String);
      return;
    }

    final message = () {
      try {
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        return decoded['error']?.toString() ?? 'Registration failed';
      } catch (_) {
        return 'Registration failed';
      }
    }();

    throw Exception(message);
  }

  Future<String> forgotPassword({required String email}) async {
    final url = Uri.parse('$_baseUrl/api/forgot-password');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email}),
    );

    final data = jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode == 200) {
      return data['message'] as String;
    }

    throw Exception(data['error']?.toString() ?? 'Failed to send reset link');
  }

  Future<void> socialLogin({
    required String provider,
    required String email,
    String? displayName,
  }) async {
    final url = Uri.parse('$_baseUrl/api/social-login');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'provider': provider,
        'email': email,
        'displayName': displayName ?? email.split('@')[0],
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, data['token'] as String);
      final user = data['user'] as Map<String, dynamic>;
      await prefs.setString(_emailKey, user['email'] as String);
      await prefs.setString(_nameKey, user['name'] as String);
      await prefs.setString(_roleKey, user['role'] as String);
      return;
    }

    final message = () {
      try {
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        return decoded['error']?.toString() ?? 'Social login failed';
      } catch (_) {
        return 'Social login failed';
      }
    }();

    throw Exception(message);
  }
}
