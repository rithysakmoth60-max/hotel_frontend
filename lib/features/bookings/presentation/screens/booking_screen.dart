import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:hotel_frontend/core/constants/api_constants.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  List<dynamic> _myBookingsList = [];
  bool _isLoading = true;
  String _errorMsg = '';

  @override
  void initState() {
    super.initState();
    _fetchUserBookings();
  }

  // 🌟 មុខងារចម្បង៖ ហៅទៅកាន់ API Laravel (GET /api/bookings) ដើម្បីទាញប្រវត្តិកក់បន្ទប់
  Future<void> _fetchUserBookings() async {
    setState(() {
      _isLoading = true;
      _errorMsg = '';
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      final response = await Dio().get(
        '${ApiConstants.baseUrl}/bookings', // រត់ទៅកាន់មុខងារ myBookings() ក្នុង Laravel
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        setState(() {
          _myBookingsList = response.data['data'];
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMsg = 'Failed to load bookings context data.';
          _isLoading = false;
        });
      }
    } on DioException catch (de) {
      setState(() {
        _errorMsg = de.response?.data['message'] ?? 'Network error occurred.';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMsg = 'An unexpected error occurred.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryBlue = Color(0xFF2563EB);
    const Color textDark = Color(0xFF1E293B);
    const Color textGrey = Color(0xFF94A3B8);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'My Bookings',
          style: TextStyle(
            color: textDark,
            fontSize: 20,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.5,
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: primaryBlue))
          : _errorMsg.isNotEmpty
          ? _buildErrorState(_errorMsg, primaryBlue, textDark)
          : _myBookingsList.isEmpty
          ? _buildEmptyState(textGrey, textDark)
          : RefreshIndicator(
              onRefresh: _fetchUserBookings,
              color: primaryBlue,
              child: ListView.builder(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(24),
                itemCount: _myBookingsList.length,
                itemBuilder: (context, index) {
                  final booking = _myBookingsList[index];

                  // ទាញយកទិន្នន័យ Hotel និង Room ពី Nested Relationship របស់ Laravel
                  final hotelName = booking['hotel'] != null
                      ? booking['hotel']['name']
                      : 'Unknown Hotel';
                  final roomTypeName =
                      (booking['room'] != null &&
                          booking['room']['room_type'] != null)
                      ? booking['room']['room_type']['name']
                      : 'Standard Room';
                  final roomNumber = booking['room'] != null
                      ? booking['room']['room_number']
                      : 'N/A';

                  // រៀបចំកាលបរិច្ឆេទឱ្យស្អាត
                  final checkIn = DateTime.parse(booking['check_in_date']);
                  final checkOut = DateTime.parse(booking['check_out_date']);
                  final status = booking['status'] ?? 'pending';

                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.01),
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ជួរទី១៖ ឈ្មោះសណ្ឋាគារ និងស្លាក Status (Badge)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                hotelName,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                  color: textDark,
                                ),
                              ),
                            ),
                            _buildStatusBadge(status),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$roomTypeName (Room $roomNumber)',
                          style: const TextStyle(
                            color: primaryBlue,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),

                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 14),
                          child: Divider(height: 1, color: Color(0xFFF1F5F9)),
                        ),

                        // ជួរទី២៖ បង្ហាញកាលបរិច្ឆេទស្នាក់នៅ
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'CHECK-IN',
                                  style: TextStyle(
                                    color: textGrey,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  DateFormat('EEE, MMM dd').format(checkIn),
                                  style: const TextStyle(
                                    color: textDark,
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const Icon(
                              Icons.arrow_forward,
                              color: textGrey,
                              size: 16,
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                const Text(
                                  'CHECK-OUT',
                                  style: TextStyle(
                                    color: textGrey,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  DateFormat('EEE, MMM dd').format(checkOut),
                                  style: const TextStyle(
                                    color: textDark,
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),

                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 14),
                          child: Divider(height: 1, color: Color(0xFFF1F5F9)),
                        ),

                        // ជួរទី៣៖ បង្ហាញចំនួនភ្ញៀវ និងតម្លៃសរុបដែលបានបង់
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.group_outlined,
                                  size: 16,
                                  color: textGrey,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${booking['total_guests']} Guests',
                                  style: const TextStyle(
                                    color: textDark,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              '\$${double.parse(booking['total_amount'].toString()).toStringAsFixed(2)}',
                              style: const TextStyle(
                                color: textDark,
                                fontSize: 16,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ).animate().fade().slideY(begin: 0.08);
                },
              ),
            ),
    );
  }

  // Widget បង្កើតស្លាកបង្ហាញស្ថានភាព (Status Badge)
  Widget _buildStatusBadge(String status) {
    final bool isConfirmed = status.toLowerCase() == 'confirmed';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isConfirmed ? const Color(0xFFDCFCE7) : const Color(0xFFFEF9C3),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: isConfirmed
              ? const Color(0xFF166534)
              : const Color(0xFF854D0E),
          fontSize: 10,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }

  Widget _buildEmptyState(Color textGrey, Color textDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.confirmation_number_outlined,
            size: 54,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 16),
          const Text(
            'No Bookings Found',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            'Your active and past hotel reservations will appear here.',
            style: TextStyle(color: textGrey, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error, Color primaryBlue, Color textDark) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
            const SizedBox(height: 16),
            Text(
              error,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _fetchUserBookings,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryBlue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Try Again',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
