import 'package:flutter/material.dart';
import 'package:hotel_frontend/features/hotels/presentation/screens/home_screen.dart';
import 'package:hotel_frontend/features/hotels/presentation/screens/search_screen.dart';
import 'package:hotel_frontend/features/bookings/presentation/screens/booking_screen.dart';
import 'package:hotel_frontend/features/profile/presentation/screens/profile_screen.dart';

class MainScreen extends StatefulWidget {
  final int initialIndex;
  final String? searchQuery;

  const MainScreen({super.key, this.initialIndex = 0, this.searchQuery});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late int _currentIndex;
  late List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _initScreens();
  }

  void _initScreens() {
    _screens = [
      const HomeScreen(),
      SearchScreen(initialQuery: widget.searchQuery),
      const BookingScreen(),
      const ProfileScreen(),
    ];
  }

  @override
  void didUpdateWidget(covariant MainScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.searchQuery != oldWidget.searchQuery ||
        widget.initialIndex != oldWidget.initialIndex) {
      setState(() {
        _currentIndex = widget.initialIndex;
        _initScreens();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color navBgColor = Color(0xFF0F172A);
    const Color primaryBlue = Color(0xFF2563EB);
    const Color textGrey = Color(0xFF64748B);

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: navBgColor,
          border: Border(top: BorderSide(color: Color(0xFF1E293B), width: 1.0)),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          type: BottomNavigationBarType.fixed,
          backgroundColor: navBgColor,
          selectedItemColor: primaryBlue,
          unselectedItemColor: textGrey,
          selectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 11,
          ),
          unselectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 11,
          ),
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined, size: 22),
              activeIcon: Icon(Icons.home_filled, size: 22),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.search_rounded, size: 22),
              activeIcon: Icon(Icons.search_rounded, size: 22),
              label: 'Search',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.confirmation_number_outlined, size: 22),
              activeIcon: Icon(Icons.confirmation_number, size: 22),
              label: 'Bookings',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded, size: 22),
              activeIcon: Icon(Icons.person_rounded, size: 22),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
