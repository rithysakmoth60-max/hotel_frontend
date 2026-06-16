import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hotel_frontend/core/constants/api_constants.dart';
import 'package:hotel_frontend/core/network/api_client.dart';

class HotelService {
  final ApiClient _apiClient = ApiClient();

  /// 🏨 មុខងារទាញយកបញ្ជីសណ្ឋាគារទាំងអស់ពី Laravel API
  Future<List<dynamic>?> getHotels() async {
    try {
      // 🔑 ទាញយកសោរ Token ពី SharedPreferences មកប្រើប្រាស់អូតូ
      final prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('auth_token');

      // 🌟 ហៅទៅកាន់ ApiConstants.hotels ឬផ្លូវរត់ /hotels ឱ្យបានត្រឹមត្រូវ
      final response = await _apiClient.dio.get(
        '${ApiConstants.baseUrl}/hotels',
        options: Options(
          headers: {
            if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
            'Accept': 'application/json', // 🔑 បង្ខំឱ្យ Laravel ត្រូវតែឆ្លើយតបជា JSON ដាច់ខាត ការពារការបាញ់ HTML Error
          },
          validateStatus: (status) => true, // ស្ទាក់ចាប់គ្រប់ Status Code ទាំងអស់ មិនឱ្យ Dio ផ្ទុះបុក Crash ងាប់កូដចោល
        ),
      );

      // 🌟 🔑 ប្រព័ន្ធស្កែនការពារ៖ បើ Server Crash រួចលួចបាញ់កូដ HTML Error មក វានឹងដឹងខ្លួនទប់ទល់ភ្លាម
      if (response.data is String || response.headers.value('content-type')?.contains('text/html') == true) {
        debugPrint('❌ HOTEL SERVICE DETECTED SERVER CRASH: Response is HTML instead of JSON.');
        return null;
      }

      // បើ Server ឆ្លើយតបជោគជ័យ ២០០ 
      if (response.statusCode == 200 && response.data['success'] == true) {
        return response.data['data'] as List<dynamic>; // បោះ List Raw Maps ទៅឱ្យ Provider ជាអ្នកច្នៃបន្ត
      } else {
        debugPrint('❌ HOTEL API RETURNED ERROR STATE: Code ${response.statusCode} | ${response.data}');
        return null;
      }

    } on DioException catch (de) {
      debugPrint('❌ DIO NETWORK EXCEPTION INSIDE HOTEL SERVICE: ${de.message}');
      return null;
    } catch (e) {
      debugPrint('❌ CRITICAL UNKNOWN ERROR INSIDE HOTEL SERVICE: $e');
      return null;
    }
  }
}