import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hotel_frontend/core/constants/api_constants.dart';
import 'package:hotel_frontend/core/network/api_client.dart';

class AuthService {
  final ApiClient _apiClient = ApiClient();

  Future<Map<String, dynamic>?> login(String email, String password) async {
    try {
      final response = await _apiClient.dio.post(
        '${ApiConstants.baseUrl}/login',
        data: {'email': email, 'password': password},
      );

      if (response.statusCode == 200) {
        final data =
            response.data; // This is the map containing 'token' and 'user'

        // Save token to local disk storage
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', data['token']);

        return data; //  Return the whole map to the AuthProvider
      }
      return null;
    } catch (e) {
      rethrow; // Pass the DioException up to the provider to catch it cleanly
    }
  }

  // --- Add a matching register return statement if needed ---
  Future<Map<String, dynamic>?> register(
    String name,
    String email,
    String password,
  ) async {
    try {
      final response = await _apiClient.dio.post(
        '${ApiConstants.baseUrl}/register',
        data: {'name': name, 'email': email, 'password': password},
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = response.data;
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', data['token']);
        return data;
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> logout() async {
    // Standard clear network commands here...
  }
}
