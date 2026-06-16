import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:hotel_frontend/features/hotels/models/hotel_model.dart';
import 'package:hotel_frontend/features/hotels/presentation/screens/check_availability_screen.dart';

class HotelDetailScreen extends StatefulWidget {
  final HotelModel hotel;

  const HotelDetailScreen({super.key, required this.hotel});

  @override
  State<HotelDetailScreen> createState() => _HotelDetailScreenState();
}

class _HotelDetailScreenState extends State<HotelDetailScreen> {
  bool _isFavorite = false;
  int _currentImageIndex = 0;

  // 🌟 🔑 គន្លឹះស្លាប់រស់សម្រាប់ Thesis៖ បង្កើតបញ្ជីផ្លូវរត់រូបភាពដូរតាមលេខ ID របស់សណ្ឋាគារអូតូ
  List<String> get _hotelImages {
    final id = widget
        .hotel
        .id; // ចាប់យកលេខ ID របស់សណ្ឋាគារពី database (1, 2, 3, 4, 5, 6, 7)
    return [
      'assets/images/hotel_${id}_1.jpg', // រូបទី១ (រូបធំខាងឆ្វេង)
      'assets/images/hotel_${id}_2.jpg', // រូបទី២ (រូបតូចលើខាងស្តាំ)
      'assets/images/hotel_${id}_3.jpg', // រូបទី៣ (រូបតូចក្រោមខាងស្តាំ)
      'assets/images/hotel_${id}_1.jpg', // រូបទី៤ (Gallery ក្រោម)
      'assets/images/hotel_${id}_2.jpg', // រូបទី៥ (Gallery ក្រោម)
    ];
  }

  // 🌟 មុខងារចុចបើកមើលផ្ទាំងរូបភាពធំ ពង្រីកអូសមើលបានសេរី
  void _openFullImageGallery(BuildContext context, int initialIndex) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.close, color: Colors.white, size: 24),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: PageView.builder(
            itemCount: _hotelImages.length,
            controller: PageController(initialPage: initialIndex),
            itemBuilder: (context, index) {
              return InteractiveViewer(
                clipBehavior: Clip.none,
                maxScale: 4.0,
                child: Center(
                  child: Hero(
                    tag: 'hotel_gallery_${widget.hotel.id}_$index',
                    child: Image.asset(
                      _hotelImages[index],
                      fit: BoxFit.contain,
                      // 🛡️ បើរកឈ្មោះ file រូបថតសណ្ឋាគារនោះមិនឃើញ កុំឲ្យ Crash ឲ្យធ្លាក់មកបង្ហាញរូប default នេះភ្លាម
                      errorBuilder: (context, error, stackTrace) => Image.asset(
                        'assets/images/sokha-hotel.jpg',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryBlue = Color(0xFF2563EB);
    const Color textDark = Color(0xFF1E293B);
    const Color textGrey = Color(0xFF64748B);

    final double screenWidth = MediaQuery.of(context).size.width;
    final bool isMobile = screenWidth < 700;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: textDark, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.hotel.name,
          style: const TextStyle(
            color: textDark,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              _isFavorite ? Icons.favorite : Icons.favorite_border,
              color: _isFavorite ? Colors.red : textDark,
            ),
            onPressed: () => setState(() => _isFavorite = !_isFavorite),
          ),
          IconButton(
            icon: const Icon(Icons.share_outlined, color: textDark),
            onPressed: () {},
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 16.0 : 24.0,
            vertical: 20,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- ១. TOP HEADER BAR: ឈ្មោះ និងលំដាប់ផ្កាយ ---
              Row(
                children: List.generate(
                  widget.hotel.starRating,
                  (index) =>
                      const Icon(Icons.star, color: Colors.amber, size: 16),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                widget.hotel.name,
                style: TextStyle(
                  fontSize: isMobile ? 22 : 28,
                  fontWeight: FontWeight.w900,
                  color: textDark,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  const Icon(Icons.location_on, color: primaryBlue, size: 16),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${widget.hotel.address ?? "Daun Penh"}, ${widget.hotel.city}, Cambodia - Great location',
                      style: const TextStyle(
                        color: primaryBlue,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // --- ២. PREMIUM BOOKING.COM GRID GALLERY VIEW (D_IMAGES) ---
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // រូបភាពធំផ្នែកខាងឆ្វេង (ចុចមើលបាន)
                  Expanded(
                    flex: 3,
                    child: GestureDetector(
                      onTap: () => _openFullImageGallery(context, 0),
                      child: Hero(
                        tag: 'hotel_gallery_${widget.hotel.id}_0',
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.asset(
                            _hotelImages[0],
                            height: isMobile ? 180 : 280,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Image.asset(
                                  'assets/images/sokha-hotel.jpg', // រូបភាពការពារពេលដាច់ file
                                  height: isMobile ? 180 : 280,
                                  fit: BoxFit.cover,
                                ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  // រូបភាពតូចៗផ្នែកខាងស្តាំ
                  Expanded(
                    flex: 2,
                    child: Column(
                      children: [
                        GestureDetector(
                          onTap: () => _openFullImageGallery(context, 1),
                          child: Hero(
                            tag: 'hotel_gallery_${widget.hotel.id}_1',
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.asset(
                                _hotelImages[1],
                                height: isMobile ? 85 : 135,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    Image.asset(
                                      'assets/images/RiverSide.jpg',
                                      height: isMobile ? 85 : 135,
                                      fit: BoxFit.cover,
                                    ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        GestureDetector(
                          onTap: () => _openFullImageGallery(context, 2),
                          child: Hero(
                            tag: 'hotel_gallery_${widget.hotel.id}_2',
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.asset(
                                _hotelImages[2],
                                height: isMobile ? 85 : 135,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    Image.asset(
                                      'assets/images/Bkk1.jpg',
                                      height: isMobile ? 85 : 135,
                                      fit: BoxFit.cover,
                                    ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ).animate().fade(),

              const SizedBox(height: 10),
              // របារ Gallery ជួរដេកពីក្រោម
              Row(
                children: List.generate(4, (index) {
                  final imgPath =
                      _hotelImages[(index + 1) % _hotelImages.length];
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => _openFullImageGallery(
                        context,
                        (index + 1) % _hotelImages.length,
                      ),
                      child: Container(
                        margin: EdgeInsets.only(right: index == 3 ? 0 : 10),
                        height: isMobile ? 50 : 75,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.asset(
                            imgPath,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Image.asset(
                                  'assets/images/sokha-hotel.jpg',
                                  fit: BoxFit.cover,
                                ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),

              const SizedBox(height: 30),

              // --- ៣. PROPERTY HIGHLIGHTS ---
              const Text(
                'Property highlights',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: textDark,
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _buildHighlightCard(
                    Icons.spa_outlined,
                    'Wellness',
                    'Massage',
                    screenWidth,
                  ),
                  _buildHighlightCard(
                    Icons.local_parking_outlined,
                    'Free Parking',
                    'Private',
                    screenWidth,
                  ),
                  _buildHighlightCard(
                    Icons.wifi,
                    'Free WiFi',
                    'High-speed',
                    screenWidth,
                  ),
                ],
              ),

              const SizedBox(height: 30),

              // --- ៤. RESPONSIVE ABOUT TEXT VS ACTION CARD ---
              if (isMobile)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildAboutSection(widget.hotel.description, textDark),
                    const SizedBox(height: 24),
                    _buildReserveActionCard(primaryBlue, textDark, textGrey),
                  ],
                )
              else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: _buildAboutSection(
                        widget.hotel.description,
                        textDark,
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      flex: 2,
                      child: _buildReserveActionCard(
                        primaryBlue,
                        textDark,
                        textGrey,
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAboutSection(String description, Color textDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'About this property',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: textDark,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          description,
          style: const TextStyle(
            color: Color(0xFF475569),
            height: 1.6,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Most popular facilities',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: textDark,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 16,
          runSpacing: 10,
          children: [
            _buildMiniFacility(Icons.pool, 'Outdoor pool'),
            _buildMiniFacility(Icons.wifi, 'Free WiFi'),
            _buildMiniFacility(Icons.local_parking, 'Free parking'),
            _buildMiniFacility(Icons.family_restroom, 'Family rooms'),
            _buildMiniFacility(Icons.fitness_center, 'Fitness center'),
          ],
        ),
      ],
    );
  }

  Widget _buildReserveActionCard(
    Color primaryBlue,
    Color textDark,
    Color textGrey,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFBFDBFE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Wonderful',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: textDark,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: primaryBlue,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  '9.2',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Guests loved the terrace views and professional staff.',
            style: TextStyle(color: textGrey, fontSize: 12, height: 1.4),
          ),
          const Divider(height: 24, color: Color(0xFFBFDBFE)),
          Row(
            children: [
              const Icon(
                Icons.check_circle_outline,
                color: Colors.green,
                size: 16,
              ),
              const SizedBox(width: 8),
              Text(
                'Free cancellation anytime',
                style: TextStyle(
                  color: textDark,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => CheckAvailabilityScreen(
                      hotelId: widget.hotel.id,
                      hotelName: widget.hotel.name,
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryBlue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Reserve Now',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHighlightCard(
    IconData icon,
    String title,
    String subtitle,
    double screenWidth,
  ) {
    final double cardWidth = screenWidth < 700 ? (screenWidth - 44) / 3 : 180;
    return Container(
      width: cardWidth,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF2563EB), size: 20),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(fontSize: 9, color: Color(0xFF94A3B8)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniFacility(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.green.shade700, size: 16),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF334155),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
