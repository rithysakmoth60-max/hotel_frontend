import 'package:dio/dio.dart';
import 'package:hotel_frontend/core/constants/api_constants.dart';
import 'package:hotel_frontend/core/network/api_client.dart';
import 'package:hotel_frontend/features/bookings/models/room_model.dart';
import 'package:hotel_frontend/features/bookings/models/booking_history_model.dart';

class BookingService {
  final ApiClient _apiClient = ApiClient();

  // 1. Fetch available rooms for a specific hotel
  Future<List<RoomModel>> getHotelRooms(int hotelId) async {
    try {
      final response = await _apiClient.dio.get(
        '${ApiConstants.hotels}/$hotelId',
      );

      if (response.statusCode == 200) {
        List<dynamic> roomsJson = response.data['data']['rooms'];
        // We only want to show rooms that aren't currently under maintenance
        return roomsJson
            .map((json) => RoomModel.fromJson(json))
            .where((room) => room.status == 'available')
            .toList();
      }
      return [];
    } catch (e) {
      throw 'Failed to load rooms.';
    }
  }

  // 2. Submit the reservation to Laravel
  Future<bool> createBooking({
    required int hotelId,
    required int roomId,
    required String checkInDate,
    required String checkOutDate,
    required int totalGuests,
  }) async {
    try {
      final response = await _apiClient.dio.post(
        ApiConstants.bookings,
        data: {
          'hotel_id': hotelId,
          'room_id': roomId,
          'check_in_date': checkInDate,
          'check_out_date': checkOutDate,
          'total_guests': totalGuests,
        },
      );

      // Laravel returns 201 Created on success
      return response.statusCode == 201;
    } on DioException catch (e) {
      throw e.response?.data['message'] ??
          'Booking failed. Room may be unavailable.';
    }
  }

  // 3. Fetch booking history for the logged-in user
  Future<List<BookingHistoryModel>> getBookingHistory() async {
    try {
      final response = await _apiClient.dio.get(ApiConstants.bookings);

      if (response.statusCode == 200) {
        List<dynamic> data = response.data['data'];
        return data.map((json) => BookingHistoryModel.fromJson(json)).toList();
      }
      return [];
    } catch (e) {
      throw 'Failed to load booking history.';
    }
  }
}
