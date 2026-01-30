import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  final Dio _dio = Dio();
  // Using localhost for Android emulator (10.0.2.2) or iOS local (localhost)
  // Attempting to be generic, but for now specific to Android Emulator as 'runnable locally' often implies that.
  // Ideally this is configurable.
  static const String baseUrl = 'http://192.168.49.1:3000';

  Future<String?> login(String identifier, String password) async {
    try {
      final response = await _dio.post(
        '$baseUrl/auth/login',
        data: {'identifier': identifier, 'password': password},
      );

      if (response.statusCode == 200) {
        final token = response.data['token'];
        final userId = response.data['user']['id'];
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('jwt_token', token);
        await prefs.setString('user_id', userId);
        return null; // No error
      }
      return 'Login failed';
    } on DioException catch (e) {
      if (e.response != null) {
        return e.response?.data['error'] ?? 'Login failed';
      }
      return 'Network error: ${e.message}';
    } catch (e) {
      return 'An error occurred: $e';
    }
  }

  Future<String?> signup(
    String name,
    String email,
    String phone,
    String password,
  ) async {
    try {
      final response = await _dio.post(
        '$baseUrl/auth/signup',
        data: {
          'name': name,
          'email': email,
          'phone': phone,
          'password': password,
        },
      );

      if (response.statusCode == 201) {
        return null; // Success
      }
      return 'Signup failed';
    } on DioException catch (e) {
      if (e.response != null) {
        return e.response?.data['error'] ?? 'Signup failed';
      }
      return 'Network error: ${e.message}';
    } catch (e) {
      return 'An error occurred: $e';
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('jwt_token');
    await prefs.remove('user_id');
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey('jwt_token');
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('jwt_token');
  }
}
