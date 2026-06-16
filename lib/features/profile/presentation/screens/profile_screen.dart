import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:hotel_frontend/features/auth/presentation/providers/auth_provider.dart';
import 'package:hotel_frontend/features/auth/presentation/screens/onboarding_screen.dart';
import 'package:hotel_frontend/core/presentation/main_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  String _getInitials(String name) {
    if (name.isEmpty) return 'U';
    List<String> nameParts = name.trim().split(' ');
    if (nameParts.length >= 2) {
      return '${nameParts[0][0]}${nameParts[1][0]}'.toUpperCase();
    }
    return nameParts[0][0].toUpperCase();
  }

  void _handleLogoutPipeline(BuildContext context) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(color: Color(0xFF2563EB)),
      ),
    );

    // 🌟 ហៅលុប Token ទាំង Backend និង Frontend រលូន
    await context.read<AuthProvider>().logout();

    if (!context.mounted) return;
    Navigator.of(context).pop();

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const OnboardingScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryBlue = Color(0xFF2563EB);
    const Color textDark = Color(0xFF0F172A);
    const Color textGrey = Color(0xFF64748B);

    // 🌟 ចាប់យក State របស់ Real User ពី AuthProvider ផ្ទាល់
    final authProvider = context.watch<AuthProvider>();
    final String userName = authProvider.user?.name ?? 'Guest User';
    final String userEmail = authProvider.user?.email ?? 'guest@example.com';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Profile',
          style: TextStyle(
            color: textDark,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            // --- ១. ផ្នែកព័ត៌មានគណនីខាងលើ ---
            Container(
              width: double.infinity,
              color: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 32),
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: primaryBlue.withOpacity(0.1),
                        child: Text(
                          _getInitials(
                            userName,
                          ), // 🌟 ឡើងអក្សរកាត់តាមឈ្មោះពិតប្រាកដ
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            color: primaryBlue,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: primaryBlue,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.camera_alt,
                          color: Colors.white,
                          size: 16,
                        ),
                      ),
                    ],
                  ).animate().scale(
                    curve: Curves.easeOutBack,
                    duration: 400.ms,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    userName, // 🌟 ឈ្មោះពិតមកពី Database
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: textDark,
                    ),
                  ).animate().fade(delay: 150.ms),
                  const SizedBox(height: 4),
                  Text(
                    userEmail, // 🌟 អ៊ីមែលពិតមកពី Database
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: textGrey,
                    ),
                  ).animate().fade(delay: 200.ms),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // --- ២. បញ្ជីការកំណត់ផ្សេងៗ ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Account Settings',
                    style: TextStyle(
                      color: textGrey,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 12),

                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      children: [
                        _buildMenuTile(
                          Icons.person_outline,
                          'Personal Info',
                          textDark,
                          () {},
                        ),
                        _buildDivider(),
                        _buildMenuTile(
                          Icons.confirmation_number_outlined,
                          'My Bookings',
                          textDark,
                          () {
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const MainScreen(initialIndex: 2),
                              ),
                              (route) => false,
                            );
                          },
                        ),
                        _buildDivider(),
                        _buildMenuTile(
                          Icons.payment_outlined,
                          'Payment Methods',
                          textDark,
                          () {},
                        ),
                        _buildDivider(),
                        _buildMenuTile(
                          Icons.notifications_none_outlined,
                          'Notifications',
                          textDark,
                          () {},
                        ),
                      ],
                    ),
                  ).animate().slideY(begin: 0.1, curve: Curves.easeOut),

                  const SizedBox(height: 24),
                  const Text(
                    'Support & Preferences',
                    style: TextStyle(
                      color: textGrey,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 12),

                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      children: [
                        _buildMenuTile(
                          Icons.help_outline_rounded,
                          'Help Center',
                          textDark,
                          () {},
                        ),
                        _buildDivider(),
                        _buildMenuTile(
                          Icons.security_outlined,
                          'Privacy Policy',
                          textDark,
                          () {},
                        ),
                      ],
                    ),
                  ).animate().slideY(
                    begin: 0.1,
                    delay: 100.ms,
                    curve: Curves.easeOut,
                  ),

                  const SizedBox(height: 32),

                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton.icon(
                      onPressed: () => _handleLogoutPipeline(context),
                      icon: const Icon(
                        Icons.logout,
                        color: Colors.red,
                        size: 20,
                      ),
                      label: const Text(
                        'Log Out',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.red,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFEF2F2),
                        elevation: 0,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: const BorderSide(color: Color(0xFFFEE2E2)),
                        ),
                      ),
                    ),
                  ).animate().fade(delay: 200.ms),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuTile(
    IconData icon,
    String title,
    Color textDark,
    VoidCallback onTapAction,
  ) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: const Color(0xFF475569), size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: textDark,
        ),
      ),
      trailing: const Icon(
        Icons.arrow_forward_ios,
        color: Color(0xFF94A3B8),
        size: 14,
      ),
      onTap: onTapAction,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    );
  }

  Widget _buildDivider() {
    return const Divider(
      height: 1,
      thickness: 1,
      indent: 56,
      color: Color(0xFFF1F5F9),
    );
  }
}
