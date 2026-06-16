import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:hotel_frontend/features/auth/presentation/providers/auth_provider.dart';
import 'package:hotel_frontend/features/auth/presentation/screens/register_screen.dart';
import 'package:hotel_frontend/core/presentation/main_screen.dart';
import 'package:hotel_frontend/features/admin/presentation/screens/admin_dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String _extractUserRole(dynamic user) {
    if (user == null) return 'customer';

    try {
      final json = user.toJson();
      if (json is Map<String, dynamic>) {
        return (json['role'] ?? json['userRole'] ?? json['type'] ?? 'customer').toString();
      }
    } catch (_) {}

    try {
      final role = user.role;
      if (role is String && role.isNotEmpty) return role;
    } catch (_) {}

    try {
      final userRole = user.userRole;
      if (userRole is String && userRole.isNotEmpty) return userRole;
    } catch (_) {}

    return 'customer';
  }

  void _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      FocusScope.of(
        context,
      ).unfocus(); // ទម្លាក់ក្តារចុច (Keyboard) ចុះក្រោមដោយសុវត្ថិភាព

      final authProvider = context.read<AuthProvider>();

      // ហៅទៅកាន់ប្រព័ន្ធ Login របស់ Provider
      final success = await authProvider.login(
        _emailController.text.trim(),
        _passwordController.text,
      );

      if (!mounted) return;

      if (success) {
        // អានទិន្នន័យ Role ចេញពី State ផ្ទាល់ភ្លាមៗ លឿនជាងអានពី SharedPreferences
        final String userRole = _extractUserRole(authProvider.user);

        if (!mounted) return;

        // រុញទៅកាន់ទំព័រ Dashboard តាមប្រភេទ Role ដាច់ដោយឡែក
        if (userRole == 'admin') {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (context) => const AdminDashboardScreen(),
            ),
            (route) =>
                false, // លុប Stack ចាស់ចោលទាំងអស់ ការពារកុំឱ្យ Admin ចុច Back មកវិញបាន
          );
        } else {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const MainScreen()),
            (route) => false,
          );
        }
      } else {
        // បង្ហាញផ្ទាំង Error បែបទំនើប (Snackbar Floating)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Login failed. Please check your email and password and try again.',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.redAccent.shade700,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // watch ទៅកាន់ isLoading ដើម្បីតាមដានសភាពនៃការចុចប៊ូតុង
    final isLoading = context.watch<AuthProvider>().isLoading;
    const Color primaryBlue = Color(0xFF2563EB);
    const Color textDark = Color(0xFF0F172A);
    const Color textGrey = Color(0xFF64748B);

    return Scaffold(
      backgroundColor: const Color(
        0xFFF8FAFC,
      ), // ពណ៌ផ្ទៃខាងក្រោយបែប Premium Off-White
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // --- ផ្នែក BRAND LOGO (ឌីហ្សាញបែបទំនើប) ---
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: primaryBlue.withOpacity(0.1),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.hexagon_outlined,
                      size: 48,
                      color: primaryBlue,
                    ),
                  ).animate().scale(
                    duration: 400.ms,
                    curve: Curves.easeOutBack,
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'HOTELIFY',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: primaryBlue,
                      letterSpacing: 3.0,
                    ),
                  ).animate().fade(delay: 200.ms),
                  const SizedBox(height: 32),

                  // --- ផ្ទាំងសន្លឹក Form ពណ៌ស (Glassmorphic Container Look) ---
                  Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(28),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.03),
                              blurRadius: 30,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Welcome Back!',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                                color: textDark,
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Sign in to continue your luxury stay',
                              style: TextStyle(
                                color: textGrey,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 28),

                            // --- ប្រអប់បញ្ចូល Email ---
                            const Text(
                              'EMAIL ADDRESS',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: textGrey,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextThemeField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              hintText: 'name@example.com',
                              prefixIcon: Icons.mail_outline_rounded,
                              validator: (value) =>
                                  value!.isEmpty || !value.contains('@')
                                  ? 'Enter a valid email address'
                                  : null,
                            ),
                            const SizedBox(height: 20),

                            // --- ប្រអប់បញ្ចូល Password ---
                            const Text(
                              'PASSWORD',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: textGrey,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextThemeField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              hintText: '••••••••',
                              prefixIcon: Icons.lock_outline_rounded,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: textGrey,
                                  size: 20,
                                ),
                                onPressed: () => setState(
                                  () => _obscurePassword = !_obscurePassword,
                                ),
                              ),
                              validator: (value) => value!.length < 6
                                  ? 'Password must be 6+ characters'
                                  : null,
                            ),

                            // --- ប៊ូតុងភ្លេចលេខសម្ងាត់ ---
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: () {},
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                ),
                                child: const Text(
                                  'Forgot Password?',
                                  style: TextStyle(
                                    color: primaryBlue,
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),

                            // --- 🌟 ប៊ូតុង LOGIN ---
                            SizedBox(
                              width: double.infinity,
                              height: 54,
                              child: ElevatedButton(
                                onPressed: isLoading ? null : _handleLogin,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: primaryBlue,
                                  disabledBackgroundColor: primaryBlue
                                      .withOpacity(
                                        0.6,
                                      ), // រក្សាពណ៌ខៀវស្រាលពេលដើរ Loading
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  elevation: 0,
                                ),
                                child: isLoading
                                    ? const SizedBox(
                                        height: 22,
                                        width: 22,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2.5,
                                        ),
                                      )
                                    : const Text(
                                        'Sign In',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                              ),
                            ),
                          ],
                        ),
                      )
                      .animate()
                      .fade(delay: 150.ms)
                      .slideY(begin: 0.1, curve: Curves.easeOut),
                  const SizedBox(height: 28),

                  // --- ផ្នែកគ្របដណ្តប់ប៊ូតុង Social Logins ---
                  const Row(
                    children: [
                      Expanded(child: Divider(color: Color(0xFFE2E8F0))),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          'Or continue with',
                          style: TextStyle(
                            color: textGrey,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Expanded(child: Divider(color: Color(0xFFE2E8F0))),
                    ],
                  ).animate().fade(delay: 300.ms),
                  const SizedBox(height: 20),

                  Row(
                    children: [
                      Expanded(
                        child: _buildSocialBtn(
                          icon: Icons.g_mobiledata,
                          label: 'Google',
                          color: Colors.redAccent,
                          action: () {},
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildSocialBtn(
                          icon: Icons.apple,
                          label: 'Apple',
                          color: textDark,
                          action: () {},
                        ),
                      ),
                    ],
                  ).animate().fade(delay: 350.ms),
                  const SizedBox(height: 32),

                  // --- លីងសម្រាប់ចុះឈ្មោះគណនីថ្មី (Sign Up) ---
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        "Don't have an account? ",
                        style: TextStyle(
                          color: textGrey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const RegisterScreen(),
                          ),
                        ),
                        child: const Text(
                          'Sign Up',
                          style: TextStyle(
                            color: primaryBlue,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ).animate().fade(delay: 400.ms),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSocialBtn({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback action,
  }) {
    return OutlinedButton.icon(
      onPressed: action,
      icon: Icon(
        icon,
        size: icon == Icons.g_mobiledata ? 28 : 20,
        color: color,
      ),
      label: Text(
        label,
        style: const TextStyle(
          color: Color(0xFF1E293B),
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: Colors.white,
      ),
    );
  }
}

class TextThemeField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final IconData prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;

  const TextThemeField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(
        color: Color(0xFF0F172A),
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(
          color: Color(0xFF94A3B8),
          fontSize: 14,
          fontWeight: FontWeight.normal,
        ),
        prefixIcon: Icon(prefixIcon, color: const Color(0xFF94A3B8), size: 20),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        contentPadding: const EdgeInsets.symmetric(
          vertical: 16,
          horizontal: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF2563EB), width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.redAccent, width: 2),
        ),
      ),
    );
  }
}
