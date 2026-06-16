import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hotel_frontend/core/constants/api_constants.dart';

class AdminService {
  final Dio _dio = Dio();

  Future<Map<String, dynamic>?> getDashboardStats() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('auth_token');

      if (token == null || token.isEmpty) {
        debugPrint(
          '🔑 ADMIN SERVICE: Token is missing from SharedPreferences!',
        );
        return {'success': false, 'message': 'Token missing'};
      }

      // 🌟 កំណត់ទម្រង់ប្រព័ន្ធស្កែនការពារឱ្យរឹងមាំ
      final response = await _dio.get(
        '${ApiConstants.baseUrl}/admin/dashboard-stats',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept':
                'application/json', // 🔑 បង្ខំឱ្យ Laravel ត្រូវតែឆ្លើយតបជា JSON ដាច់ខាត ហាមបាញ់ HTML មក
          },
          validateStatus: (status) =>
              true, // អនុញ្ញាតឱ្យឆ្លងកាត់គ្រប់ Status កូដ ដើម្បីចាប់យក Error មកបង្ហាញ
        ),
      );

      // 🌟 🔑 ប្រព័ន្ធឆែកការពារ៖ បើ Laravel លួចបាញ់កូដ HTML Error មក វានឹងដឹងខ្លួនទប់ទល់ភ្លាម មិនឱ្យបុកផ្ទុះកូដទេ
      if (response.data is String ||
          response.headers.value('content-type')?.contains('text/html') ==
              true) {
        debugPrint(
          '❌ BACKEND CRASH DETECTED: Server responded with HTML instead of JSON!',
        );
        return {
          'success': false,
          'message':
              'Server returned HTML. (Check Laravel log inside storage/logs/laravel.log)',
        };
      }

      if (response.statusCode == 200) {
        return response.data as Map<String, dynamic>;
      } else {
        debugPrint('❌ SERVER RETURNED STATUS CODE: ${response.statusCode}');
        return {
          'success': false,
          'message': 'Server Error code: ${response.statusCode}',
        };
      }
    } catch (e) {
      debugPrint('❌ DIO ADMIN SERVICE DETECTED CRITICAL NETWORK ERROR: $e');
      rethrow;
    }
  }
}
