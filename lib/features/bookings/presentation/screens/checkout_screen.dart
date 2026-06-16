import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:hotel_frontend/core/constants/api_constants.dart'; // ប្រាកដថាប្រូមាន ApiConstants.baseUrl រួចរាល់

class CheckoutScreen extends StatefulWidget {
  final int roomId;
  final String hotelName;
  final String roomType;
  final String roomNumber;
  final double pricePerNight;
  final DateTime checkInDate;
  final DateTime checkOutDate;
  final int adultsCount;
  final int roomsCount;

  const CheckoutScreen({
    super.key,
    required this.roomId,
    required this.hotelName,
    required this.roomType,
    required this.roomNumber,
    required this.pricePerNight,
    required this.checkInDate,
    required this.checkOutDate,
    required this.adultsCount,
    required this.roomsCount,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  String _selectedPaymentMethod = 'aba';
  bool _isSubmitting = false;
  void _handleConfirmBooking(double grandTotal) async {
    setState(() => _isSubmitting = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      final Map<String, dynamic> bookingData = {
        'room_id': widget.roomId,
        'check_in': DateFormat('yyyy-MM-dd').format(widget.checkInDate),
        'check_out': DateFormat('yyyy-MM-dd').format(widget.checkOutDate),
        'guests': widget.adultsCount,
        'total_price': grandTotal,
        'payment_method': _selectedPaymentMethod,
      };

      final response = await Dio().post(
        '${ApiConstants.baseUrl}/bookings',
        data: bookingData,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ),
      );

      if (!mounted) return;
      setState(() => _isSubmitting = false);

      if (response.statusCode == 200 || response.statusCode == 201) {
        _showSuccessDialog();
      }
    } on DioException catch (de) {
      setState(() => _isSubmitting = false);
      debugPrint('❌ BOOKING API ERROR: ${de.response?.data}');
      _showErrorSnackBar(
        de.response?.data['message'] ?? 'Failed to complete booking.',
      );
    } catch (e) {
      setState(() => _isSubmitting = false);
      debugPrint('❌ CRITICAL FRONTEND ERROR: $e');
      _showErrorSnackBar(
        'Connection error. Please check your backend local server status.',
      );
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Icon(Icons.check_circle, color: Colors.green, size: 64),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Booking Successful!',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Your room has been saved into database. Check it out inside the Bookings tab!',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF64748B)),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // បិទ Dialog
              Navigator.pop(context); // ចាកចេញពី Checkout
              Navigator.pop(
                context,
              ); // ចាកចេញពី Check Availability ត្រឡប់ទៅកាន់ Detail screen វិញ
            },
            child: const Text(
              'Great!',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF2563EB),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent.shade700,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryBlue = Color(0xFF2563EB);
    const Color textDark = Color(0xFF1E293B);
    const Color textGrey = Color(0xFF94A3B8);

    final int totalNights = widget.checkOutDate
        .difference(widget.checkInDate)
        .inDays;
    final int safeNights = totalNights <= 0 ? 1 : totalNights;

    final double subtotal =
        widget.pricePerNight * safeNights * widget.roomsCount;
    final double taxAndFees = subtotal * 0.1;
    final double grandTotal = subtotal + taxAndFees;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundColor: const Color(0xFFF1F5F9),
            child: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios_new,
                color: textDark,
                size: 18,
              ),
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ),
        title: const Text(
          'Checkout',
          style: TextStyle(
            color: textDark,
            fontSize: 20,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.5,
          ),
        ),
      ),
      body: _isSubmitting
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(color: primaryBlue),
                  const SizedBox(height: 16),
                  Text(
                    'Saving your booking to database...',
                    style: TextStyle(
                      color: textDark,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // --- ១. កាតសង្ខេបព័ត៌មានបន្ទប់ (Booking Summary Card) ---
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.01),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.hotelName,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  color: textDark,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${widget.roomType} (Room ${widget.roomNumber})',
                                style: const TextStyle(
                                  color: primaryBlue,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 16),
                                child: Divider(
                                  height: 1,
                                  color: Color(0xFFF1F5F9),
                                ),
                              ),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  _buildSummaryDetail(
                                    'CHECK-IN',
                                    DateFormat(
                                      'EEE, MMM dd',
                                    ).format(widget.checkInDate),
                                    textGrey,
                                    textDark,
                                  ),
                                  Container(
                                    height: 30,
                                    width: 1,
                                    color: const Color(0xFFE2E8F0),
                                  ),
                                  _buildSummaryDetail(
                                    'CHECK-OUT',
                                    DateFormat(
                                      'EEE, MMM dd',
                                    ).format(widget.checkOutDate),
                                    textGrey,
                                    textDark,
                                  ),
                                  Container(
                                    height: 30,
                                    width: 1,
                                    color: const Color(0xFFE2E8F0),
                                  ),
                                  _buildSummaryDetail(
                                    'STAY',
                                    '$safeNights Nights',
                                    textGrey,
                                    textDark,
                                  ),
                                ],
                              ),
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 16),
                                child: Divider(
                                  height: 1,
                                  color: Color(0xFFF1F5F9),
                                ),
                              ),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.group_outlined,
                                    size: 18,
                                    color: textGrey,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '${widget.adultsCount} Adults',
                                    style: const TextStyle(
                                      color: textDark,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(width: 20),
                                  const Icon(
                                    Icons.meeting_room_outlined,
                                    size: 18,
                                    color: textGrey,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '${widget.roomsCount} Room${widget.roomsCount > 1 ? "s" : ""}',
                                    style: const TextStyle(
                                      color: textDark,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ).animate().fade().slideY(begin: 0.1),

                        const SizedBox(height: 28),
                        const Text(
                          'Payment Method',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: textDark,
                          ),
                        ),
                        const SizedBox(height: 14),

                        // --- ២. ផ្នែកជ្រើសរើសវិធីទូទាត់ប្រាក់ ---
                        _buildPaymentTile(
                          'aba',
                          'ABA PAY',
                          Icons.account_balance_wallet_outlined,
                          primaryBlue,
                          textDark,
                        ),
                        const SizedBox(height: 12),
                        _buildPaymentTile(
                          'wing',
                          'Wing Bank',
                          Icons.monetization_on_outlined,
                          primaryBlue,
                          textDark,
                        ),
                        const SizedBox(height: 12),
                        _buildPaymentTile(
                          'card',
                          'Credit or Debit Card',
                          Icons.credit_card_outlined,
                          primaryBlue,
                          textDark,
                        ),

                        const SizedBox(height: 28),
                        const Text(
                          'Price Details',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: textDark,
                          ),
                        ),
                        const SizedBox(height: 14),

                        // --- ៣. កាតបង្ហាញតម្លៃលម្អិត ---
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.01),
                                blurRadius: 16,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              _buildPriceRow(
                                '\$${widget.pricePerNight.toStringAsFixed(0)} x $safeNights nights (x${widget.roomsCount} Room)',
                                subtotal,
                                textDark,
                                textDark,
                                false,
                              ),
                              const SizedBox(height: 12),
                              _buildPriceRow(
                                'VAT & Service fees (10%)',
                                taxAndFees,
                                textGrey,
                                textDark,
                                false,
                              ),
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 16),
                                child: Divider(
                                  height: 1,
                                  color: Color(0xFFF1F5F9),
                                ),
                              ),
                              _buildPriceRow(
                                'Total Price',
                                grandTotal,
                                textDark,
                                primaryBlue,
                                true,
                              ),
                            ],
                          ),
                        ).animate().fade(delay: 150.ms),
                      ],
                    ),
                  ),
                ),

                // --- ៤. ប៊ូតុងបញ្ជាក់ការកក់ចុងក្រោយ (STICKY BOTTOM BUTTON) ---
                Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(
                      top: BorderSide(color: Color(0xFFF1F5F9), width: 1),
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                  child: SafeArea(
                    child: SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: () => _handleConfirmBooking(grandTotal),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryBlue,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          'Confirm & Pay Now',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildSummaryDetail(
    String title,
    String value,
    Color titleColor,
    Color valueColor,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: titleColor,
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: valueColor,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentTile(
    String val,
    String name,
    IconData icon,
    Color primaryBlue,
    Color textDark,
  ) {
    final bool isSelected = _selectedPaymentMethod == val;
    return GestureDetector(
      onTap: () => setState(() => _selectedPaymentMethod = val),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? primaryBlue : const Color(0xFFF1F5F9),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  color: isSelected ? primaryBlue : const Color(0xFF64748B),
                  size: 22,
                ),
                const SizedBox(width: 14),
                Text(
                  name,
                  style: TextStyle(
                    color: textDark,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            Radio<String>(
              value: val,
              groupValue: _selectedPaymentMethod,
              activeColor: primaryBlue,
              onChanged: (value) {
                if (value != null)
                  setState(() => _selectedPaymentMethod = value);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceRow(
    String label,
    double amount,
    Color labelColor,
    Color priceColor,
    bool isTotal,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: labelColor,
            fontSize: isTotal ? 16 : 14,
            fontWeight: isTotal ? FontWeight.w900 : FontWeight.w500,
          ),
        ),
        Text(
          '\$${amount.toStringAsFixed(2)}',
          style: TextStyle(
            color: priceColor,
            fontSize: isTotal ? 20 : 15,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }
}
