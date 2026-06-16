import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:provider/provider.dart';
import 'package:hotel_frontend/features/auth/presentation/providers/auth_provider.dart';
import 'package:hotel_frontend/features/hotels/presentation/providers/hotel_provider.dart';
import 'package:hotel_frontend/features/bookings/presentation/providers/booking_provider.dart';
import 'package:hotel_frontend/features/admin/presentation/providers/admin_provider.dart';
import 'package:hotel_frontend/features/admin/presentation/providers/admin_hotel_provider.dart';
import 'package:hotel_frontend/features/admin/presentation/providers/admin_room_provider.dart';
import 'package:hotel_frontend/features/admin/presentation/providers/admin_booking_customer_provider.dart';
import 'package:hotel_frontend/core/presentation/main_screen.dart';
import 'package:hotel_frontend/features/auth/presentation/screens/onboarding_screen.dart';
import 'package:hotel_frontend/features/admin/presentation/screens/admin_dashboard_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => HotelProvider()),
        ChangeNotifierProvider(create: (_) => BookingProvider()),
        ChangeNotifierProvider(create: (_) => AdminProvider()),
        ChangeNotifierProvider(create: (_) => AdminHotelProvider()),
        ChangeNotifierProvider(create: (_) => AdminRoomProvider()),
        ChangeNotifierProvider(create: (_) => AdminBookingCustomerProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyCustomScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
  };
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthProvider>().checkAuthStatus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();

    Widget getHomeScreen() {
      if (authProvider.user != null) {
        if (authProvider.user!.role == 'admin')
          return const AdminDashboardScreen();
        return const MainScreen(initialIndex: 0);
      }
      return const OnboardingScreen();
    }

    return MaterialApp(
      title: 'Hotelify',
      debugShowCheckedModeBanner: false,
      scrollBehavior: MyCustomScrollBehavior(),
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2563EB)),
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
      ),
      home: getHomeScreen(),
    );
  }
}
