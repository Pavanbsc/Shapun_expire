import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_service.dart';

// Simple model class
class ExpiryItem {
  final String id;
  final String title;
  final String category;
  final DateTime expiryDate;
  final String status;
  final String? notes;

  ExpiryItem({
    required this.id,
    required this.title,
    required this.category,
    required this.expiryDate,
    required this.status,
    this.notes,
  });

  factory ExpiryItem.fromJson(Map<String, dynamic> json) {
    return ExpiryItem(
      id: json['id'],
      title: json['title'],
      category: json['category'],
      expiryDate: DateTime.parse(json['expiryDate']),
      status: json['status'],
      notes: json['notes'],
    );
  }

  int get daysRemaining {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final expiry = DateTime(expiryDate.year, expiryDate.month, expiryDate.day);
    return expiry.difference(today).inDays;
  }
}

class ItemService {
  final Dio _dio = Dio(BaseOptions(baseUrl: AuthService.baseUrl));

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('jwt_token');
  }

  Future<List<ExpiryItem>> getItems({String? status}) async {
    try {
      final token = await _getToken();
      if (token == null) return [];

      final response = await _dio.get(
        '/expiry-items',
        queryParameters: status != null ? {'status': status} : null,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 200) {
        final List data = response.data;
        return data.map((json) => ExpiryItem.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      debugPrint('Error fetching items: $e');
      return [];
    }
  }

  Future<bool> createItem(Map<String, dynamic> data) async {
    try {
      final token = await _getToken();
      if (token == null) return false;

      final response = await _dio.post(
        '/expiry-items',
        data: data,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      return response.statusCode == 201;
    } catch (e) {
      debugPrint('Error creating item: $e');
      return false;
    }
  }

  Future<Map<String, dynamic>?> extractExpiry(String filePath) async {
    final url = '${AuthService.baseUrl}/uploads/extract-expiry';
    debugPrint('Extracting from: $filePath');
    debugPrint('Target URL: $url');
    try {
      final token = await _getToken();
      if (token == null) {
        debugPrint('Error: No JWT token found');
        return null;
      }

      String fileName = filePath.split('/').last;
      debugPrint('Uploading file: $fileName');

      FormData formData = FormData.fromMap({
        'document': await MultipartFile.fromFile(filePath, filename: fileName),
      });

      final response = await _dio.post(
        '/uploads/extract-expiry',
        data: formData,
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
          validateStatus: (status) => true, // Catch all status codes
        ),
      );

      debugPrint('Response status code: ${response.statusCode}');
      debugPrint('Response data: ${response.data}');

      if (response.statusCode == 200) {
        return response.data;
      }
      return null;
    } catch (e) {
      debugPrint('Error extracting expiry (Catch): $e');
      if (e is DioException) {
        debugPrint('Dio error type: ${e.type}');
        debugPrint('Dio error message: ${e.message}');
        debugPrint('Dio error response: ${e.response}');
      }
      return null;
    }
  }
}
