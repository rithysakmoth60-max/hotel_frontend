import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:hotel_frontend/features/hotels/presentation/providers/hotel_provider.dart';
import 'package:hotel_frontend/features/bookings/presentation/screens/checkout_screen.dart';

class CheckAvailabilityScreen extends StatefulWidget {
  final int hotelId;
  final String hotelName;

  const CheckAvailabilityScreen({
    super.key,
    required this.hotelId,
    required this.hotelName,
  });

  @override
  State<CheckAvailabilityScreen> createState() =>
      _CheckAvailabilityScreenState();
}

class _CheckAvailabilityScreenState extends State<CheckAvailabilityScreen> {
  DateTime _checkInDate = DateTime.now();
  DateTime _checkOutDate = DateTime.now().add(const Duration(days: 2));

  int _adultsCount = 2;
  int _roomsCount = 1;
  int? _selectedRoomId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadRooms());
  }

  void _loadRooms() {
    context.read<HotelProvider>().fetchRoomsForHotel(
      widget.hotelId,
      _adultsCount,
    );
  }

  Future<void> _selectDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDateRange: DateTimeRange(start: _checkInDate, end: _checkOutDate),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF2563EB),
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Color(0xFF1E293B),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _checkInDate = picked.start;
        _checkOutDate = picked.end;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryBlue = Color(0xFF2563EB);
    const Color textDark = Color(0xFF1E293B);
    const Color textGrey = Color(0xFF94A3B8);

    final hotelProvider = context.watch<HotelProvider>();
    final roomsList = hotelProvider.rooms;
    final isLoading = hotelProvider.isLoading;

    return Scaffold(
      backgroundColor: Colors.white,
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
        title: Text(
          widget.hotelName,
          style: const TextStyle(
            color: textDark,
            fontSize: 20,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.5,
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),
          // --- ១. ផ្ទាំងគ្រប់គ្រងការជ្រើសរើសថ្ងៃខែ និងចំនួនភ្ញៀវ ---
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              children: [
                GestureDetector(
                  onTap: _selectDateRange,
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFF1F5F9)),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.calendar_month_outlined,
                          color: primaryBlue,
                          size: 22,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Check-in',
                                style: TextStyle(
                                  color: textGrey,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                DateFormat('MMM dd, yyyy').format(_checkInDate),
                                style: const TextStyle(
                                  color: textDark,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          height: 24,
                          width: 1,
                          color: const Color(0xFFE2E8F0),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Check-out',
                                style: TextStyle(
                                  color: textGrey,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                DateFormat(
                                  'MMM dd, yyyy',
                                ).format(_checkOutDate),
                                style: const TextStyle(
                                  color: textDark,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFF1F5F9)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Adults',
                              style: TextStyle(
                                color: textGrey,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _buildCounterBtn(Icons.remove, () {
                                  if (_adultsCount > 1) {
                                    setState(() {
                                      _adultsCount--;
                                      _selectedRoomId = null;
                                    });
                                    _loadRooms();
                                  }
                                }),
                                Text(
                                  '$_adultsCount',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: textDark,
                                  ),
                                ),
                                _buildCounterBtn(Icons.add, () {
                                  if (_adultsCount < 5) {
                                    setState(() {
                                      _adultsCount++;
                                      _selectedRoomId = null;
                                    });
                                    _loadRooms();
                                  }
                                }),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFF1F5F9)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Rooms',
                              style: TextStyle(
                                color: textGrey,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _buildCounterBtn(Icons.remove, () {
                                  if (_roomsCount > 1)
                                    setState(() => _roomsCount--);
                                }),
                                Text(
                                  '$_roomsCount',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: textDark,
                                  ),
                                ),
                                _buildCounterBtn(Icons.add, () {
                                  if (_roomsCount < 5)
                                    setState(() => _roomsCount++);
                                }),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(24, 24, 24, 12),
            child: Text(
              'Available Rooms',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: textDark,
              ),
            ),
          ),

          // --- ២. បញ្ជីបង្ហាញកាតបន្ទប់ទំនេរ (DYNAMIC ROOM FEED DISPLAY) ---
          Expanded(
            child: isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: primaryBlue),
                  )
                : roomsList.isEmpty
                ? _buildEmptyState(textGrey)
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    itemCount: roomsList.length,
                    itemBuilder: (context, index) {
                      final room = roomsList[index];
                      final int currentRoomId = int.parse(
                        room['id'].toString(),
                      );
                      final bool isSelected = _selectedRoomId == currentRoomId;

                      final String roomTypeName = room['room_type'] != null
                          ? room['room_type']['name']
                          : 'Standard Room';
                      final int bedCount =
                          roomTypeName.toLowerCase().contains('twin') ||
                              roomTypeName.toLowerCase().contains('deluxe')
                          ? 2
                          : 1;

                      // 🌟 🔑 ដំណោះស្រាយស្លាប់រស់៖ ទាញយករូបភាពបន្ទប់ដាច់ដោយឡែកពីគ្នា ចេញពីជួរ `image_url` របស់ Database
                      final String roomImageUrl =
                          room['room_type'] != null &&
                              room['room_type']['image_url'] != null
                          ? room['room_type']['image_url'].toString()
                          : 'assets/images/room_standard.jpg';

                      return GestureDetector(
                        onTap: () =>
                            setState(() => _selectedRoomId = currentRoomId),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 14),
                          padding: const EdgeInsets.all(
                            12,
                          ), // រួមតូចបន្តិចដើម្បីទុកកន្លែងដាក់រូប
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isSelected
                                  ? primaryBlue
                                  : const Color(0xFFF1F5F9),
                              width: isSelected ? 2 : 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: isSelected
                                    ? primaryBlue.withOpacity(0.05)
                                    : Colors.black.withOpacity(0.02),
                                blurRadius: 14,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              // 🌟 🔑 ថែមបន្ទះបង្ហាញរូបភាពបន្ទប់ពិតៗ (Real System Room Thumbnail) នៅចំហៀងខាងឆ្វេងកាត
                              ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: SizedBox(
                                  width: 85,
                                  height: 85,
                                  child: Image.asset(
                                    roomImageUrl,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (
                                          context,
                                          error,
                                          stackTrace,
                                        ) => Image.asset(
                                          'assets/images/room_standard1.jpg', // រូបភាពខែលការពារ
                                          fit: BoxFit.cover,
                                        ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),

                              // ផ្នែកអក្សរលម្អិតកណ្តាល
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      roomTypeName,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w900,
                                        color: textDark,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Wrap(
                                      spacing: 10,
                                      runSpacing: 4,
                                      children: [
                                        _buildRoomDetailIcon(
                                          Icons.meeting_room_outlined,
                                          'Room ${room['room_number']}',
                                          textGrey,
                                        ),
                                        _buildRoomDetailIcon(
                                          Icons.king_bed_outlined,
                                          '$bedCount ${bedCount > 1 ? "Beds" : "Bed"}',
                                          textGrey,
                                        ),
                                        _buildRoomDetailIcon(
                                          Icons.person_outline,
                                          'Max: ${room['capacity']}',
                                          textGrey,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),

                              // ផ្នែកបង្ហាញតម្លៃខាងស្តាំ
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '\$${double.parse(room['price_per_night'].toString()).toStringAsFixed(0)}',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w900,
                                      color: primaryBlue,
                                    ),
                                  ),
                                  const Text(
                                    'per night',
                                    style: TextStyle(
                                      color: textGrey,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),

          // --- ៣. ប៊ូតុងរុញទិន្នន័យទៅកាន់ទំព័រទូទាត់ប្រាក់ ---
          Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(color: Color(0xFFF1F5F9), width: 1),
              ),
            ),
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: _selectedRoomId == null
                    ? null
                    : () {
                        final selectedRoom = roomsList.firstWhere(
                          (r) =>
                              int.parse(r['id'].toString()) == _selectedRoomId,
                        );
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => CheckoutScreen(
                              roomId: selectedRoom['id'],
                              hotelName: widget.hotelName,
                              roomType: selectedRoom['room_type'] != null
                                  ? selectedRoom['room_type']['name']
                                  : 'Standard Room',
                              roomNumber: selectedRoom['room_number']
                                  .toString(),
                              pricePerNight: double.parse(
                                selectedRoom['price_per_night'].toString(),
                              ),
                              checkInDate: _checkInDate,
                              checkOutDate: _checkOutDate,
                              adultsCount: _adultsCount,
                              roomsCount: _roomsCount,
                            ),
                          ),
                        );
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryBlue,
                  disabledBackgroundColor: const Color(0xFFF1F5F9),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  _selectedRoomId == null
                      ? 'Select a Room to Continue'
                      : 'Continue to Checkout',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: _selectedRoomId == null ? textGrey : Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCounterBtn(IconData icon, VoidCallback action) {
    return InkWell(
      onTap: action,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Icon(icon, size: 14, color: const Color(0xFF1E293B)),
      ),
    );
  }

  Widget _buildRoomDetailIcon(IconData icon, String label, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(Color textGrey) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.bed_outlined, size: 48, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            'No rooms match this occupancy limit.',
            style: TextStyle(
              color: textGrey,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    ).animate().fade();
  }
}
