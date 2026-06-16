import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hotel_frontend/core/constants/api_constants.dart';

class AdminHotelProvider extends ChangeNotifier {
  final Dio _dio = Dio();
  List<dynamic> _hotels = [];
  bool _isLoading = false;
  String _errorMessage = '';

  List<dynamic> get hotels => _hotels;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  // ក្បាលម៉ាស៊ីនទាញយកសោរ Header Token អូតូ
  Future<Options> _getOptions() async {
    final prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('auth_token');
    return Options(
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );
  }

  // ១. Fetch List Hotels
  Future<void> fetchAdminHotels() async {
    _isLoading = true;
    _errorMessage = '';
    Future.microtask(() => notifyListeners());

    try {
      final options = await _getOptions();
      final response = await _dio.get(
        '${ApiConstants.baseUrl}/admin/manage-hotels',
        options: options,
      );
      if (response.statusCode == 200 && response.data['success'] == true) {
        _hotels = response.data['data'] ?? [];
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ២. Create Hotel
  Future<bool> addHotel(Map<String, dynamic> hotelData) async {
    _isLoading = true;
    notifyListeners();
    try {
      final options = await _getOptions();
      final response = await _dio.post(
        '${ApiConstants.baseUrl}/admin/manage-hotels',
        data: hotelData,
        options: options,
      );
      if (response.statusCode == 201 && response.data['success'] == true) {
        await fetchAdminHotels(); // ទាញយកបច្ចុប្បន្នភាពថ្មីភ្លាមៗ
        return true;
      }
    } catch (e) {
      debugPrint('Add hotel error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return false;
  }

  // ៣. Update Hotel
  Future<bool> editHotel(int id, Map<String, dynamic> hotelData) async {
    try {
      final options = await _getOptions();
      final response = await _dio.put(
        '${ApiConstants.baseUrl}/admin/manage-hotels/$id',
        data: hotelData,
        options: options,
      );
      if (response.statusCode == 200 && response.data['success'] == true) {
        await fetchAdminHotels();
        return true;
      }
    } catch (e) {
      debugPrint('Edit hotel error: $e');
    }
    return false;
  }

  // ៤. Delete Hotel
  Future<bool> deleteHotel(int id) async {
    try {
      final options = await _getOptions();
      final response = await _dio.delete(
        '${ApiConstants.baseUrl}/admin/manage-hotels/$id',
        options: options,
      );
      if (response.statusCode == 200 && response.data['success'] == true) {
        _hotels.removeWhere((hotel) => hotel['id'] == id);
        notifyListeners();
        return true;
      }
    } catch (e) {
      debugPrint('Delete hotel error: $e');
    }
    return false;
  }
}
