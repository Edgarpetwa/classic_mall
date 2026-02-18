import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiService {
  static const String _baseUrl = 'http://192.168.1.113:4000';

  Future<Map<String, dynamic>> fetchDashboardSummary() async {
    final response =
        await http.get(Uri.parse('$_baseUrl/api/dashboard/summary'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }
    throw Exception('Failed to load dashboard summary');
  }

  Future<List<dynamic>> fetchRecentActivity() async {
    final response =
        await http.get(Uri.parse('$_baseUrl/api/activity/recent'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    }
    throw Exception('Failed to load recent activity');
  }

  Future<List<dynamic>> fetchTenants({
    String? search,
    String? status,
  }) async {
    final uri = Uri.parse('$_baseUrl/api/tenants').replace(queryParameters: {
      if (search != null && search.isNotEmpty) 'search': search,
      if (status != null && status.isNotEmpty) 'status': status,
    });

    final response = await http.get(uri);
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    }
    throw Exception('Failed to load tenants');
  }

  Future<int> createTenant({
    required String name,
    required String unit,
    String? category,
    String? phone,
    String? email,
    required int rentAmount,
    required String startDate,
    required String endDate,
  }) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/api/tenants'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'unit': unit,
        'category': category,
        'phone': phone,
        'email': email,
        'rentAmount': rentAmount,
        'startDate': startDate,
        'endDate': endDate,
      }),
    );

    if (response.statusCode == 201) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return data['id'] as int;
    }

    throw Exception('Failed to create tenant');
  }

  Future<void> updateTenant(
    int id, {
    String? name,
    String? unit,
    String? category,
    String? phone,
    String? email,
  }) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/api/tenants/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'name': name,
        'unit': unit,
        'category': category,
        'phone': phone,
        'email': email,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update tenant');
    }
  }

  Future<void> deleteTenant(int id) async {
    final response = await http.delete(
      Uri.parse('$_baseUrl/api/tenants/$id'),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete tenant');
    }
  }

  Future<Map<String, dynamic>> fetchTenantDetails(int id) async {
    final response =
        await http.get(Uri.parse('$_baseUrl/api/tenants/$id/details'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as Map<String, dynamic>;
    }
    throw Exception('Failed to load tenant details');
  }

  Future<List<dynamic>> fetchNotifications() async {
    final response =
        await http.get(Uri.parse('$_baseUrl/api/notifications'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    }
    throw Exception('Failed to load notifications');
  }

  Future<List<dynamic>> fetchExpiringContracts() async {
    final response =
        await http.get(Uri.parse('$_baseUrl/api/contracts/expiring'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body) as List<dynamic>;
    }
    throw Exception('Failed to load expiring contracts');
  }

  Future<void> renewContract({
    required int contractId,
    required String newEndDate,
  }) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/api/contracts/$contractId'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'endDate': newEndDate}),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to renew contract');
    }
  }
}

