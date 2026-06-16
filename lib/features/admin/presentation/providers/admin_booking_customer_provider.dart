import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hotel_frontend/core/constants/api_constants.dart';

class AdminBookingCustomerProvider extends ChangeNotifier {
  final Dio _dio = Dio();
  List<dynamic> _bookings = [];
  List<dynamic> _customers = [];
  bool _isLoading = false;

  List<dynamic> get bookings => _bookings;
  List<dynamic> get customers => _customers;
  bool get isLoading => _isLoading;

  Future<Options> _getOptions() async {
    final prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('auth_token');
    return Options(
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );
  }

  // ទាញយកទិន្នន័យកក់បន្ទប់ទាំងអស់
  Future<void> fetchAllBookings() async {
    _isLoading = true;
    Future.microtask(() => notifyListeners());
    try {
      final response = await _dio.get(
        '${ApiConstants.baseUrl}/admin/bookings/all',
        options: await _getOptions(),
      );
      if (response.data['success'] == true)
        _bookings = response.data['data'] ?? [];
    } catch (e) {
      debugPrint('Error bookings fetch: $e');
    }
    _isLoading = false;
    notifyListeners();
  }

  // កែប្រែស្ថានភាព Booking Status
  Future<bool> updateStatus(int id, String status) async {
    try {
      final response = await _dio.patch(
        '${ApiConstants.baseUrl}/admin/bookings/$id/status',
        data: {'status': status},
        options: await _getOptions(),
      );
      if (response.data['success'] == true) {
        await fetchAllBookings(); // Reload ឡើងវិញភ្លាម
        return true;
      }
    } catch (e) {
      debugPrint('Error status patch: $e');
    }
    return false;
  }

  // ទាញយកបញ្ជីអតិថិជនទាំងអស់
  Future<void> fetchAllCustomers() async {
    _isLoading = true;
    Future.microtask(() => notifyListeners());
    try {
      final response = await _dio.get(
        '${ApiConstants.baseUrl}/admin/customers',
        options: await _getOptions(),
      );
      if (response.data['success'] == true)
        _customers = response.data['data'] ?? [];
    } catch (e) {
      debugPrint('Error customers fetch: $e');
    }
    _isLoading = false;
    notifyListeners();
  }
}
