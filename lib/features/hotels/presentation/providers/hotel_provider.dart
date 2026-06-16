import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hotel_frontend/core/constants/api_constants.dart';
import 'package:hotel_frontend/core/network/api_client.dart';
import 'package:hotel_frontend/features/hotels/models/hotel_model.dart';

class HotelProvider with ChangeNotifier {
  final ApiClient _apiClient = ApiClient();

  List<HotelModel> _hotels = [];
  List<dynamic> _rooms = [];
  bool _isLoading = false;
  String _errorMessage = '';

  List<HotelModel> get hotels => _hotels;
  List<dynamic> get rooms => _rooms;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  // --- 🏨 ១. មុខងារទាញយកបញ្ជីសណ្ឋាគារសម្រាប់ Dashboard ---
  Future<void> fetchHotels() async {
    _isLoading = true;
    _errorMessage = '';
    Future.microtask(() => notifyListeners());

    try {
      final prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('auth_token');

      // 🌟 ហៅទៅកាន់ URL Wamp របស់ប្រូ: http://127.0.0.1/hotel_backend/public/api/hotels
      final response = await _apiClient.dio.get(
        '${ApiConstants.baseUrl}/hotels',
        options: Options(
          headers: {
            if (token != null) 'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
          validateStatus: (status) => true,
        ),
      );

      // 🛡️ ឆែកការពារ Server Crash (បាញ់ HTML មកជំនួស JSON)
      if (response.data is String ||
          response.headers.value('content-type')?.contains('text/html') ==
              true) {
        debugPrint('❌ BACKEND ERROR: Server returned HTML instead of JSON.');
        _errorMessage = 'Server config error. Check laravel.log';
        return;
      }

      // 🌟 🔑 ឆែក 'status' == 'success' ឱ្យត្រូវតាម Laravel Controller របស់ប្រូត្រង់ផ្នែកសណ្ឋាគារ
      if (response.statusCode == 200 && response.data['status'] == 'success') {
        final List<dynamic> hotelData = response.data['data'] ?? [];

        // បកប្រែ JSON ទៅជា Object Model
        _hotels = hotelData.map((json) => HotelModel.fromJson(json)).toList();
        _errorMessage = '';
        debugPrint(
          '🚀 SUCCESSFULLY FETCHED ${hotels.length} HOTELS FROM WAMP!',
        );
      } else {
        _errorMessage =
            response.data['message'] ?? 'Failed to synchronize hotel listings.';
        debugPrint('❌ API ERROR STATE: ${response.data}');
      }
    } on DioException catch (de) {
      debugPrint('❌ DIO ERROR: ${de.message}');
      _errorMessage = 'Network communication failure.';
    } catch (e, stacktrace) {
      debugPrint('❌ MODEL PARSING ERROR: $e');
      debugPrint('❌ STACKTRACE: $stacktrace');
      _errorMessage = 'Error parsing hotel assets.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // --- 🛏️ ២. មុខងារទាញយកបន្ទប់ទំនេរសម្រាប់សណ្ឋាគារនីមួយៗ ---
  Future<void> fetchRoomsForHotel(int hotelId, int guestCount) async {
    _isLoading = true;
    _errorMessage = '';
    _rooms = []; // សម្អាតទិន្នន័យចាស់ចោលមុនសិន ការពារកុំឱ្យដើរជាន់គ្នា
    Future.microtask(() => notifyListeners());

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      // 🌟 បាញ់ Request ទៅកាន់ Wamp Server: /api/hotels/{id}/rooms?guests=1
      final response = await _apiClient.dio.get(
        '${ApiConstants.baseUrl}/hotels/$hotelId/rooms',
        queryParameters: {'guests': guestCount},
        options: Options(
          headers: {
            if (token != null) 'Authorization': 'Bearer $token',
            'Accept':
                'application/json', // បង្ខំយកតែ JSON ការពារការបាញ់ HTML មកគាំង App
          },
          validateStatus: (status) => true,
        ),
      );

      // 🛡️ ឆែកការពារ Server Crash ត្រង់ផ្នែកបន្ទប់
      if (response.data is String ||
          response.headers.value('content-type')?.contains('text/html') ==
              true) {
        debugPrint('❌ ROOM API ERROR: Server returned HTML instead of JSON.');
        _errorMessage = 'Server configuration error.';
        return;
      }

      // 🌟 🔑 ជួសជុលចម្បងតាម LOG៖ ដូរមកឆែកសោរ 'success' == true ឱ្យត្រូវតាមរចនាសម្ព័ន្ធ JSON របស់បន្ទប់ពិតប្រាកដ
      if (response.statusCode == 200 && response.data['success'] == true) {
        _rooms = response.data['data'] ?? [];
        _errorMessage = '';
        debugPrint(
          '🚀 SUCCESSFULLY FETCHED ${_rooms.length} ROOMS FOR HOTEL ID: $hotelId FROM WAMP!',
        );
      } else {
        _errorMessage =
            response.data['message'] ?? 'No matching accommodations found.';
        debugPrint('⚠️ ROOM API REJECTED: ${response.data}');
      }
    } on DioException catch (de) {
      debugPrint('❌ DIO ROOM FETCH ERROR: ${de.message}');
      _errorMessage = 'Network communication failure.';
    } catch (e) {
      debugPrint('❌ CRITICAL ROOM PARSING ERROR: $e');
      _errorMessage = 'Could not process room inventories.';
    } finally {
      _isLoading = false;
      notifyListeners(); // 🌟 🔑 បង្ខំឱ្យ UI អេក្រង់ Check Availability គូររូបបន្ទប់ឡើងវិញភ្លាមៗ
    }
  }

  void clearStateData() {
    _hotels = [];
    _rooms = [];
    _errorMessage = '';
    _isLoading = false;
    notifyListeners();
  }
}
