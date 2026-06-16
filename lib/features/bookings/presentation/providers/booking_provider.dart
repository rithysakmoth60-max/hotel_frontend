import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hotel_frontend/core/constants/api_constants.dart';
import 'package:hotel_frontend/core/network/api_client.dart';
import 'package:hotel_frontend/features/bookings/models/room_model.dart';

class BookingProvider with ChangeNotifier {
  final ApiClient _apiClient = ApiClient();

  bool _isLoading = false;
  String _errorMessage = '';

  List<RoomModel> _rooms = [];
  List<dynamic> _myBookings = [];

  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  List<RoomModel> get rooms => _rooms;
  List<dynamic> get myBookings => _myBookings;

  // --- 1. Fetch available rooms for a specific hotel ---
  Future<void> fetchRooms(int hotelId) async {
    _isLoading = true;
    _errorMessage = '';
    _rooms = []; // Clear previous data so old rooms don't blink on screen
    // Prevent UI microtask frame scheduling bugs
    Future.microtask(() => notifyListeners());

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      final response = await _apiClient.dio.get(
        '${ApiConstants.baseUrl}/hotels/$hotelId/rooms',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 200) {
        final List<dynamic> roomData = response.data['data'];
        _rooms = roomData.map((json) => RoomModel.fromJson(json)).toList();
      }
    } on DioException catch (de) {
      debugPrint('❌ DIO ROOM FETCH ERROR: ${de.response?.data}');
      _errorMessage =
          de.response?.data['message'] ?? 'Failed to load hotel rooms.';
    } catch (e, stacktrace) {
      debugPrint('❌ CRITICAL ROOM PARSING ERROR: $e');
      debugPrint('❌ STACKTRACE: $stacktrace');
      _errorMessage = 'An unexpected error occurred while parsing rooms data.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // --- 2. Fetch the logged-in customer's booking history ---
  Future<void> fetchMyBookings() async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      final response = await _apiClient.dio.get(
        '${ApiConstants.baseUrl}/bookings',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 200) {
        _myBookings = response.data['data'];
      }
    } on DioException catch (de) {
      debugPrint('❌ DIO BOOKINGS HISTORY ERROR: ${de.response?.data}');
      _errorMessage =
          de.response?.data['message'] ??
          'Failed to load your bookings history.';
    } catch (e) {
      _errorMessage = 'Failed to load your bookings.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // --- 3. Send the new booking/payment to Laravel ---
  // In booking_provider.dart:
  Future<bool> submitBooking({
    required int hotelId,
    required int roomId,
    required String checkIn,
    required String checkOut,
    required int guests,
  }) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      final response = await _apiClient.dio.post(
        '${ApiConstants.baseUrl}/bookings',
        data: {
          'hotel_id': hotelId,
          'room_id': roomId,
          'check_in': checkIn,
          'check_out': checkOut,
          'guests': guests,
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return true; // Booking Created Successfully!
      }
      return false;
    } on DioException catch (e) {
      debugPrint('❌ DIO BOOKING SUBMIT ERROR: ${e.response?.data}');
      _errorMessage =
          e.response?.data['message'] ??
          'Payment processing failed. Please try again.';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
