import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:hotel_frontend/features/auth/presentation/providers/auth_provider.dart';
import 'package:hotel_frontend/features/auth/presentation/screens/login_screen.dart';
import 'package:hotel_frontend/features/admin/presentation/providers/admin_provider.dart';
import 'package:hotel_frontend/features/admin/presentation/providers/admin_hotel_provider.dart';
import 'package:hotel_frontend/features/admin/presentation/providers/admin_room_provider.dart';
import 'package:hotel_frontend/features/admin/presentation/providers/admin_booking_customer_provider.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminProvider>().fetchDashboardStats();
    });
  }

  void _handleLogout() async {
    await context.read<AuthProvider>().logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  String _getAppBarTitle() {
    switch (_selectedIndex) {
      case 0:
        return 'Dashboard';
      case 1:
        return 'Hotels Management';
      case 2:
        return 'Rooms Grid';
      case 3:
        return 'Bookings List';
      case 4:
        return 'Customers Logs';
      default:
        return 'Admin Panel';
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminProvider>();
    final authProvider = context.watch<AuthProvider>();
    final String currentAdminName = authProvider.user?.name ?? 'Admin';

    return LayoutBuilder(
      builder: (context, constraints) {
        bool isMobile = constraints.maxWidth < 900;
        bool isTablet =
            constraints.maxWidth >= 900 && constraints.maxWidth < 1300;

        return Scaffold(
          backgroundColor: const Color(0xFF151521),
          drawer: isMobile
              ? Drawer(child: _buildSidebar(currentAdminName, isMobile: true))
              : null,
          appBar: isMobile
              ? AppBar(
                  backgroundColor: const Color(0xFF1E1E2D),
                  elevation: 0,
                  iconTheme: const IconThemeData(color: Colors.white),
                  title: Text(
                    _getAppBarTitle(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
              : null,
          body: Row(
            children: [
              if (!isMobile) _buildSidebar(currentAdminName, isMobile: false),
              Expanded(
                child: Column(
                  children: [
                    if (!isMobile)
                      Container(
                        height: 80,
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                                  _getAppBarTitle(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                )
                                .animate(key: ValueKey(_selectedIndex))
                                .fade()
                                .slideY(begin: -0.2),
                            _buildSearchBox(),
                          ],
                        ),
                      ),
                    Expanded(
                      child: IndexedStack(
                        index: _selectedIndex,
                        children: [
                          provider.isLoading || provider.dashboardData == null
                              ? const Center(
                                  child: CircularProgressIndicator(
                                    color: Colors.blueAccent,
                                  ),
                                )
                              : _buildDashboardAnalyticsTab(
                                  provider,
                                  isMobile,
                                  isTablet,
                                ),
                          const AdminHotelsManagementTab(),
                          const AdminRoomsGridTab(),
                          const AdminBookingsManagementTab(),
                          const AdminCustomersLogTab(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ========== 🌟 🔑 ចំណុចកែប្រែទី ១៖ SIDEBAR ការពារ OVERFLOW លុះត្រាតែរួមតូចអេក្រង់ ==========
  Widget _buildSidebar(String currentAdminName, {required bool isMobile}) {
    return Container(
      width: 250,
      height: double.infinity,
      color: const Color(0xFF1E1E2D),
      child: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(24.0),
              child: Row(
                children: [
                  Icon(
                    Icons.hexagon_outlined,
                    color: Colors.blueAccent,
                    size: 28,
                  ),
                  SizedBox(width: 12),
                  Text(
                    'HOTELIFY',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.amber,
                    child: Icon(
                      Icons.admin_panel_settings,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          currentAdminName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const Text(
                          'Super Admin',
                          style: TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: [
                    _buildSidebarItem(
                      0,
                      Icons.dashboard,
                      'Dashboard',
                      isMobile,
                    ),
                    _buildSidebarItem(1, Icons.business, 'Hotels', isMobile),
                    _buildSidebarItem(2, Icons.bed, 'Rooms', isMobile),
                    _buildSidebarItem(
                      3,
                      Icons.book_online,
                      'Bookings',
                      isMobile,
                    ),
                    _buildSidebarItem(4, Icons.people, 'Customers', isMobile),
                  ],
                ),
              ),
            ),
            const Divider(color: Colors.white10, height: 1),
            ListTile(
              leading: const Icon(
                Icons.logout,
                color: Colors.redAccent,
                size: 20,
              ),
              title: const Text(
                'Logout',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
              onTap: _handleLogout,
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _buildSidebarItem(
    int index,
    IconData icon,
    String title,
    bool isMobile,
  ) {
    bool isSelected = _selectedIndex == index;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: isSelected
            ? const Color(0xFF3B82F6).withOpacity(0.15)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: isSelected ? const Color(0xFF3B82F6) : Colors.grey,
          size: 20,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey,
            fontSize: 14,
          ),
        ),
        dense: true,
        onTap: () {
          setState(() => _selectedIndex = index);
          if (isMobile && Navigator.canPop(context)) Navigator.pop(context);
        },
      ),
    );
  }

  // ========== 🌟 🔑 ចំណុចកែប្រែទី ២៖ បង្រួមកាត ANALYTICS រួមតូចដើម្បីទាញទិន្នន័យឡើងលើ ==========
  Widget _buildDashboardAnalyticsTab(
    AdminProvider provider,
    bool isMobile,
    bool isTablet,
  ) {
    final data = provider.dashboardData!;
    final List<dynamic> monthlyData = data['monthly_analytics'] ?? [];
    final roomStatus =
        data['room_status_analytics'] ??
        {'occupied': 0, 'available': 0, 'maintenance': 0};

    int crossAxisCount = isMobile ? 2 : (isTablet ? 2 : 4);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16.0 : 32.0,
        vertical: 16.0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GridView.count(
            crossAxisCount: crossAxisCount,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: isMobile
                ? 2.2
                : 2.1, // បង្ខំឱ្យកាតរួមតូចស្តើងស្អាត មិនធំដណ្ដប់អេក្រង់
            children: [
              _buildStatCard(
                'Total Hotels',
                '${data['total_hotels']}',
                Icons.business,
                const Color(0xFF2563EB),
              ),
              _buildStatCard(
                'Total Rooms',
                '${data['total_rooms']}',
                Icons.bed,
                const Color(0xFF10B981),
              ),
              _buildStatCard(
                'Total Bookings',
                '${data['total_bookings']}',
                Icons.book_online,
                const Color(0xFF8B5CF6),
              ),
              _buildStatCard(
                'Total Revenue',
                '\$${data['total_revenue']}',
                Icons.attach_money,
                const Color(0xFFF59E0B),
              ),
            ],
          ).animate().fade().slideY(begin: 0.05),

          const SizedBox(height: 20),

          Flex(
            direction: isMobile ? Axis.vertical : Axis.horizontal,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: isMobile ? 0 : 2,
                child: Container(
                  height: 240, // រួមកម្ពស់ក្រាហ្វិកឱ្យសមល្មម
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E2D),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Monthly Bookings & Revenue',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Expanded(
                        child: BarChart(
                          BarChartData(
                            alignment: BarChartAlignment.spaceAround,
                            maxY: 100,
                            titlesData: FlTitlesData(
                              show: true,
                              bottomTitles: AxisTitles(
                                sideTitles: SideTitles(
                                  showTitles: true,
                                  getTitlesWidget: (value, meta) {
                                    if (value.toInt() >= 0 &&
                                        value.toInt() < monthlyData.length) {
                                      return Padding(
                                        padding: const EdgeInsets.only(
                                          top: 6.0,
                                        ),
                                        child: Text(
                                          monthlyData[value.toInt()]['month'] ??
                                              '',
                                          style: const TextStyle(
                                            color: Colors.grey,
                                            fontSize: 9,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      );
                                    }
                                    return const Text('');
                                  },
                                ),
                              ),
                              leftTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              topTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                              rightTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false),
                              ),
                            ),
                            gridData: const FlGridData(show: false),
                            borderData: FlBorderData(show: false),
                            barGroups: List.generate(monthlyData.length, (
                              index,
                            ) {
                              return BarChartGroupData(
                                x: index,
                                barRods: [
                                  BarChartRodData(
                                    toY:
                                        (monthlyData[index]['bookings'] as num)
                                            .toDouble() *
                                        5,
                                    color: const Color(0xFF3B82F6),
                                    width: 14,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ],
                              );
                            }),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (isMobile)
                const SizedBox(height: 16)
              else
                const SizedBox(width: 16),
              Expanded(
                flex: isMobile ? 0 : 1,
                child: Container(
                  height: 240,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E2D),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Room Availability',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Expanded(
                        child: PieChart(
                          PieChartData(
                            sectionsSpace: 2,
                            centerSpaceRadius: 30,
                            sections: [
                              PieChartSectionData(
                                value:
                                    (roomStatus['available'] as num)
                                        .toDouble() +
                                    1,
                                color: const Color(0xFF10B981),
                                title: 'Avail',
                                radius: 28,
                                titleStyle: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              PieChartSectionData(
                                value: (roomStatus['occupied'] as num)
                                    .toDouble(),
                                color: const Color(0xFFEF4444),
                                title: 'Booked',
                                radius: 28,
                                titleStyle: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              PieChartSectionData(
                                value: (roomStatus['maintenance'] as num)
                                    .toDouble(),
                                color: const Color(0xFFF59E0B),
                                title: 'Maint',
                                radius: 28,
                                titleStyle: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ).animate(delay: 100.ms).fade().slideY(begin: 0.05),

          const SizedBox(height: 20),

          // បញ្ជីតារាង Recent Bookings Log ហោះឡើងមកខាងលើមើលឃើញច្បាស់ភ្លាមៗ
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E2D),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Recent Bookings Log',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Theme(
                  data: Theme.of(
                    context,
                  ).copyWith(dividerColor: Colors.white10),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: DataTable(
                      headingTextStyle: const TextStyle(
                        color: Colors.grey,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                      dataTextStyle: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                      ),
                      columnSpacing: isMobile ? 30 : 60,
                      headingRowHeight: 40,
                      dataRowHeight: 45,
                      columns: const [
                        DataColumn(label: Text('Booking ID')),
                        DataColumn(label: Text('Customer')),
                        DataColumn(label: Text('Hotel')),
                        DataColumn(label: Text('Check In')),
                        DataColumn(label: Text('Amount')),
                      ],
                      rows: (data['recent_bookings'] as List).map((booking) {
                        return DataRow(
                          cells: [
                            DataCell(
                              Text(
                                '#BKD${booking['id']}',
                                style: const TextStyle(color: Colors.grey),
                              ),
                            ),
                            DataCell(
                              Text(
                                booking['user'] != null
                                    ? booking['user']['name']
                                    : 'N/A',
                              ),
                            ),
                            DataCell(
                              Text(
                                booking['hotel'] != null
                                    ? booking['hotel']['name']
                                    : 'N/A',
                              ),
                            ),
                            DataCell(Text(booking['check_in_date'] ?? 'N/A')),
                            DataCell(
                              Text(
                                '\$${booking['total_amount']}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.amber,
                                ),
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ],
            ),
          ).animate(delay: 200.ms).fade().slideY(begin: 0.05),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2D),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.02)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(icon, color: color, size: 18),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBox() {
    return Container(
      width: 240,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2D),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Row(
        children: [
          Icon(Icons.search, color: Colors.grey, size: 18),
          SizedBox(width: 8),
          Text(
            'Search anything...',
            style: TextStyle(color: Colors.grey, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

// ==============  LIVE SUB-TABS (HOTELS, ROOMS, BOOKINGS, CUSTOMERS) ==============
class AdminHotelsManagementTab extends StatefulWidget {
  const AdminHotelsManagementTab({super.key});
  @override
  State<AdminHotelsManagementTab> createState() =>
      _AdminHotelsManagementTabState();
}

class _AdminHotelsManagementTabState extends State<AdminHotelsManagementTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<AdminHotelProvider>().fetchAdminHotels(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminHotelProvider>();
    return Scaffold(
      backgroundColor: const Color(0xFF151521),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF3B82F6),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Add New Hotel',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        onPressed: () => _showHotelFormDialog(context),
      ),
      body: provider.isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.blueAccent),
            )
          : provider.hotels.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.business, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text(
                    'No hotels setup in database yet.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => _showHotelFormDialog(context),
                    child: const Text('Add First Hotel'),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(24),
              itemCount: provider.hotels.length,
              itemBuilder: (context, index) {
                final hotel = provider.hotels[index];
                final hotelId = hotel['id'] ?? 1;
                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E2D),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          'assets/images/hotel$hotelId.jpg',
                          height: 70,
                          width: 70,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Image.asset(
                                'assets/images/sokha-hotel.jpg',
                                height: 70,
                                width: 70,
                                fit: BoxFit.cover,
                              ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              hotel['name'] ?? 'N/A',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${hotel['city'] ?? 'Phnom Penh'} — ${hotel['address'] ?? 'Cambodia'}',
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.edit,
                              color: Colors.amberAccent,
                              size: 20,
                            ),
                            onPressed: () =>
                                _showHotelFormDialog(context, hotel: hotel),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.delete,
                              color: Colors.redAccent,
                              size: 20,
                            ),
                            onPressed: () => context
                                .read<AdminHotelProvider>()
                                .deleteHotel(hotel['id']),
                          ),
                        ],
                      ),
                    ],
                  ),
                ).animate().fade().slideY(begin: 0.05);
              },
            ),
    );
  }

  void _showHotelFormDialog(
    BuildContext context, {
    Map<String, dynamic>? hotel,
  }) {
    final isEdit = hotel != null;
    final nameCtrl = TextEditingController(text: isEdit ? hotel['name'] : '');
    final cityCtrl = TextEditingController(
      text: isEdit ? hotel['city'] : 'Phnom Penh',
    );
    final addrCtrl = TextEditingController(
      text: isEdit ? hotel['address'] : '',
    );
    final descCtrl = TextEditingController(
      text: isEdit ? hotel['description'] : '',
    );
    int rating = isEdit ? hotel['star_rating'] : 5;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF1E1E2D),
          title: Text(
            isEdit ? 'Edit Hotel Details' : 'Create New Hotel Resource',
            style: const TextStyle(color: Colors.white),
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Hotel Name',
                    labelStyle: TextStyle(color: Colors.grey),
                  ),
                ),
                TextField(
                  controller: cityCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'City Location',
                    labelStyle: TextStyle(color: Colors.grey),
                  ),
                ),
                TextField(
                  controller: addrCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Full Address',
                    labelStyle: TextStyle(color: Colors.grey),
                  ),
                ),
                TextField(
                  controller: descCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    labelStyle: TextStyle(color: Colors.grey),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Text(
                      'Stars: ',
                      style: TextStyle(color: Colors.white),
                    ),
                    DropdownButton<int>(
                      dropdownColor: const Color(0xFF1E1E2D),
                      value: rating,
                      items: [1, 2, 3, 4, 5]
                          .map(
                            (e) => DropdownMenuItem(
                              value: e,
                              child: Text(
                                '$e Stars',
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setDialogState(() => rating = v ?? 5),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () async {
                final data = {
                  'name': nameCtrl.text,
                  'city': cityCtrl.text,
                  'address': addrCtrl.text,
                  'description': descCtrl.text,
                  'star_rating': rating,
                };
                bool res = isEdit
                    ? await context.read<AdminHotelProvider>().editHotel(
                        hotel['id'],
                        data,
                      )
                    : await context.read<AdminHotelProvider>().addHotel(data);
                if (context.mounted && res) Navigator.pop(context);
              },
              child: Text(isEdit ? 'Save Changes' : 'Publish Resource'),
            ),
          ],
        ),
      ),
    );
  }
}

class AdminRoomsGridTab extends StatefulWidget {
  const AdminRoomsGridTab({super.key});
  @override
  State<AdminRoomsGridTab> createState() => _AdminRoomsGridTabState();
}

class _AdminRoomsGridTabState extends State<AdminRoomsGridTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminRoomProvider>().fetchAdminRooms();
      context.read<AdminHotelProvider>().fetchAdminHotels();
    });
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'available':
        return const Color(0xFF10B981);
      case 'booked':
        return const Color(0xFFEF4444);
      case 'maintenance':
        return const Color(0xFFF59E0B);
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final roomProvider = context.watch<AdminRoomProvider>();
    final hotelProvider = context.watch<AdminHotelProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFF151521),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF10B981),
        icon: const Icon(Icons.add_to_photos, color: Colors.white),
        label: const Text(
          'Add New Room',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        onPressed: () => _showRoomFormDialog(context, hotelProvider.hotels),
      ),
      body: roomProvider.isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.blueAccent),
            )
          : roomProvider.rooms.isEmpty
          ? const Center(
              child: Text(
                'No rooms configured yet.',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                int crossAxisCount = constraints.maxWidth < 600
                    ? 1
                    : (constraints.maxWidth < 1000 ? 2 : 3);
                double aspectRatio = constraints.maxWidth < 600 ? 2.4 : 1.4;

                return GridView.builder(
                  padding: const EdgeInsets.all(24),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 16,
                    childAspectRatio: aspectRatio,
                  ),
                  itemCount: roomProvider.rooms.length,
                  itemBuilder: (context, index) {
                    final room = roomProvider.rooms[index];
                    Color statusColor = _getStatusColor(
                      room['status'] ?? 'available',
                    );

                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E1E2D),
                        borderRadius: BorderRadius.circular(16),
                        border: Border(
                          top: BorderSide(color: statusColor, width: 4),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Room ${room['room_number']}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: statusColor.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  '${room['status']}'.toUpperCase(),
                                  style: TextStyle(
                                    color: statusColor,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            room['room_type'] ?? 'Standard',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 13,
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '\$${room['price_per_night']}/n',
                                style: const TextStyle(
                                  color: Colors.amber,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(
                                      Icons.edit,
                                      color: Colors.grey,
                                      size: 18,
                                    ),
                                    onPressed: () => _showRoomFormDialog(
                                      context,
                                      hotelProvider.hotels,
                                      room: room,
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete_sweep,
                                      color: Colors.redAccent,
                                      size: 18,
                                    ),
                                    onPressed: () =>
                                        roomProvider.deleteRoom(room['id']),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ).animate().fade().scale(begin: const Offset(0.98, 0.98));
                  },
                );
              },
            ),
    );
  }

  void _showRoomFormDialog(
    BuildContext context,
    List<dynamic> hotels, {
    Map<String, dynamic>? room,
  }) {
    final isEdit = room != null;
    final numCtrl = TextEditingController(
      text: isEdit ? '${room['room_number']}' : '',
    );
    final priceCtrl = TextEditingController(
      text: isEdit ? '${room['price_per_night']}' : '',
    );
    String selectedType = isEdit
        ? (room['room_type'] ?? 'Deluxe Double')
        : 'Deluxe Double';
    String selectedStatus = isEdit
        ? (room['status'] ?? 'available')
        : 'available';
    int? selectedHotelId = isEdit
        ? room['hotel_id']
        : (hotels.isNotEmpty ? hotels.first['id'] : null);

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: const Color(0xFF1E1E2D),
          title: Text(
            isEdit ? 'Update Room' : 'Allocate New Room Unit',
            style: const TextStyle(color: Colors.white),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!isEdit)
                DropdownButtonFormField<int>(
                  dropdownColor: const Color(0xFF1E1E2D),
                  value: selectedHotelId,
                  style: const TextStyle(color: Colors.white),
                  items: hotels
                      .map(
                        (h) => DropdownMenuItem<int>(
                          value: h['id'],
                          child: Text(h['name'] ?? 'Unknown'),
                        ),
                      )
                      .toList(),
                  onChanged: (v) => setDialogState(() => selectedHotelId = v),
                ),
              if (!isEdit)
                TextField(
                  controller: numCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Room Number',
                    labelStyle: TextStyle(color: Colors.grey),
                  ),
                ),
              DropdownButtonFormField<String>(
                dropdownColor: const Color(0xFF1E1E2D),
                value: selectedType,
                style: const TextStyle(color: Colors.white),
                items: ['Standard Single', 'Deluxe Double', 'Executive Suite']
                    .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                    .toList(),
                onChanged: (v) =>
                    setDialogState(() => selectedType = v ?? 'Deluxe Double'),
              ),
              TextField(
                controller: priceCtrl,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Price Per Night (\$)',
                  labelStyle: TextStyle(color: Colors.grey),
                ),
              ),
              DropdownButtonFormField<String>(
                dropdownColor: const Color(0xFF1E1E2D),
                value: selectedStatus,
                style: const TextStyle(color: Colors.white),
                items: ['available', 'booked', 'maintenance']
                    .map(
                      (s) => DropdownMenuItem(
                        value: s,
                        child: Text(s.toUpperCase()),
                      ),
                    )
                    .toList(),
                onChanged: (v) =>
                    setDialogState(() => selectedStatus = v ?? 'available'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () async {
                final double p = double.tryParse(priceCtrl.text) ?? 50.0;
                bool res = isEdit
                    ? await context
                          .read<AdminRoomProvider>()
                          .editRoom(room['id'], {
                            'room_type': selectedType,
                            'price_per_night': p,
                            'status': selectedStatus,
                          })
                    : await context.read<AdminRoomProvider>().addRoom({
                        'hotel_id': selectedHotelId,
                        'room_number': numCtrl.text.trim(),
                        'room_type': selectedType,
                        'price_per_night': p,
                        'status': selectedStatus,
                      });
                if (context.mounted && res) Navigator.pop(context);
              },
              child: const Text('Confirm'),
            ),
          ],
        ),
      ),
    );
  }
}

class AdminBookingsManagementTab extends StatefulWidget {
  const AdminBookingsManagementTab({super.key});
  @override
  State<AdminBookingsManagementTab> createState() =>
      _AdminBookingsManagementTabState();
}

class _AdminBookingsManagementTabState
    extends State<AdminBookingsManagementTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<AdminBookingCustomerProvider>().fetchAllBookings(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminBookingCustomerProvider>();
    return Scaffold(
      backgroundColor: const Color(0xFF151521),
      body: provider.isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.blueAccent),
            )
          : provider.bookings.isEmpty
          ? const Center(
              child: Text(
                'No reservation pipelines found.',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E2D),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingTextStyle: const TextStyle(
                      color: Colors.grey,
                      fontWeight: FontWeight.bold,
                    ),
                    dataTextStyle: const TextStyle(color: Colors.white),
                    columns: const [
                      DataColumn(label: Text('ID')),
                      DataColumn(label: Text('Customer')),
                      DataColumn(label: Text('Hotel')),
                      DataColumn(label: Text('Check In')),
                      DataColumn(label: Text('Amount')),
                      DataColumn(label: Text('Status')),
                      DataColumn(label: Text('Actions')),
                    ],
                    rows: provider.bookings.map((bk) {
                      return DataRow(
                        cells: [
                          DataCell(
                            Text(
                              '#${bk['id']}',
                              style: const TextStyle(color: Colors.grey),
                            ),
                          ),
                          DataCell(
                            Text(
                              bk['user'] != null ? bk['user']['name'] : 'N/A',
                            ),
                          ),
                          DataCell(
                            Text(
                              bk['hotel'] != null ? bk['hotel']['name'] : 'N/A',
                            ),
                          ),
                          DataCell(Text(bk['check_in_date'] ?? 'N/A')),
                          DataCell(
                            Text(
                              '\$${bk['total_amount']}',
                              style: const TextStyle(
                                color: Colors.amber,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          DataCell(
                            Text(
                              '${bk['status']}'.toUpperCase(),
                              style: TextStyle(
                                color: bk['status'] == 'confirmed'
                                    ? Colors.green
                                    : Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          DataCell(
                            bk['status'] == 'pending'
                                ? Row(
                                    children: [
                                      IconButton(
                                        icon: const Icon(
                                          Icons.check_circle_outline,
                                          color: Colors.green,
                                        ),
                                        onPressed: () => context
                                            .read<
                                              AdminBookingCustomerProvider
                                            >()
                                            .updateStatus(
                                              bk['id'],
                                              'confirmed',
                                            ),
                                      ),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.cancel_outlined,
                                          color: Colors.red,
                                        ),
                                        onPressed: () => context
                                            .read<
                                              AdminBookingCustomerProvider
                                            >()
                                            .updateStatus(
                                              bk['id'],
                                              'cancelled',
                                            ),
                                      ),
                                    ],
                                  )
                                : const Icon(
                                    Icons.lock_clock,
                                    color: Colors.grey,
                                    size: 16,
                                  ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
    );
  }
}

class AdminCustomersLogTab extends StatefulWidget {
  const AdminCustomersLogTab({super.key});
  @override
  State<AdminCustomersLogTab> createState() => _AdminCustomersLogTabState();
}

class _AdminCustomersLogTabState extends State<AdminCustomersLogTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<AdminBookingCustomerProvider>().fetchAllCustomers(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminBookingCustomerProvider>();
    return Scaffold(
      backgroundColor: const Color(0xFF151521),
      body: provider.isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Colors.blueAccent),
            )
          : provider.customers.isEmpty
          ? const Center(
              child: Text(
                'No customers logs recorded.',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(24),
              itemCount: provider.customers.length,
              itemBuilder: (context, index) {
                final cust = provider.customers[index];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E2D),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.blueAccent.withOpacity(0.1),
                      child: Text(
                        cust['name'] != null && cust['name'].isNotEmpty
                            ? cust['name'][0].toUpperCase()
                            : 'U',
                        style: const TextStyle(
                          color: Colors.blueAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Text(
                      cust['name'] ?? 'N/A',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Text(
                        '📧 ${cust['email']}  |  📱 ${cust['phone'] ?? "No Phone"}',
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    trailing: const Icon(
                      Icons.verified_user,
                      color: Colors.green,
                      size: 18,
                    ),
                  ),
                ).animate().fade().slideX(begin: 0.03);
              },
            ),
    );
  }
}
