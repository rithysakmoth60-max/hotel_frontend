import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hotel_frontend/core/constants/api_constants.dart';

class AdminRoomProvider extends ChangeNotifier {
  final Dio _dio = Dio();
  List<dynamic> _rooms = [];
  bool _isLoading = false;
  String _errorMessage = '';

  List<dynamic> get rooms => _rooms;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  Future<Options> _getOptions() async {
    final prefs = await SharedPreferences.getInstance();
    final String? token = prefs.getString('auth_token');
    return Options(
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );
  }

  void _handleError(dynamic e, String context) {
    if (e is DioException) {
      _errorMessage =
          e.response?.data['message'] ?? e.message ?? 'Unknown API Error';
      debugPrint('$context DioError: ${e.response?.data}');
    } else {
      _errorMessage = e.toString();
      debugPrint('$context Error: $e');
    }
  }

  // ១. Fetch Rooms
  Future<void> fetchAdminRooms() async {
    _isLoading = true;
    _errorMessage = '';
    Future.microtask(() => notifyListeners());

    try {
      final options = await _getOptions();
      final response = await _dio.get(
        '${ApiConstants.baseUrl}/admin/manage-rooms',
        options: options,
      );
      if (response.statusCode == 200 && response.data['success'] == true) {
        _rooms = response.data['data'] ?? [];
      }
    } catch (e) {
      _handleError(e, 'Fetch Rooms');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ២. Add Room
  Future<bool> addRoom(Map<String, dynamic> roomData) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();
    try {
      final options = await _getOptions();
      final response = await _dio.post(
        '${ApiConstants.baseUrl}/admin/manage-rooms',
        data: roomData,
        options: options,
      );
      if (response.statusCode == 201 && response.data['success'] == true) {
        await fetchAdminRooms();
        return true;
      }
    } catch (e) {
      _handleError(e, 'Add Room');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return false;
  }

  // ៣. Update Room (Responsive & Optimistic UI Update)
  Future<bool> editRoom(int id, Map<String, dynamic> roomData) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();
    try {
      final options = await _getOptions();
      final response = await _dio.put(
        '${ApiConstants.baseUrl}/admin/manage-rooms/$id',
        data: roomData,
        options: options,
      );
      if (response.statusCode == 200 && response.data['success'] == true) {
        int index = _rooms.indexWhere((room) => room['id'] == id);
        if (index != -1) {
          if (response.data['data'] != null) {
            _rooms[index] = response.data['data'];
          } else {
            _rooms[index] = {..._rooms[index], ...roomData};
          }
        }
        return true;
      }
    } catch (e) {
      _handleError(e, 'Edit Room');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return false;
  }

  // ៤. Delete Room (Responsive UI)
  Future<bool> deleteRoom(int id) async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();
    try {
      final options = await _getOptions();
      final response = await _dio.delete(
        '${ApiConstants.baseUrl}/admin/manage-rooms/$id',
        options: options,
      );
      if (response.statusCode == 200 && response.data['success'] == true) {
        _rooms.removeWhere((room) => room['id'] == id);
        return true;
      }
    } catch (e) {
      _handleError(e, 'Delete Room');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return false;
  }
}
