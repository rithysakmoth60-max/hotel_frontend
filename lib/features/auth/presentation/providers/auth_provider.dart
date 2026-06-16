import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hotel_frontend/core/constants/api_constants.dart';

class UserModel {
  final int id;
  final String name;
  final String email;
  final String phone; // 🌟 ថែមថ្មី៖ លក្ខណៈសម្បត្តិលេខទូរស័ព្ទរបស់ User
  final String role;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone, // 🌟 ថែមថ្មី
    required this.role,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? 'Unknown User',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '', // 🌟 ចាប់យកតម្លៃ phone ពី JSON របស់ Laravel
      role: json['role'] ?? 'customer',
    );
  }
}

class AuthProvider extends ChangeNotifier {
  UserModel? _user;
  bool _isLoading = false;
  String _token = '';
  String _errorMessage = '';

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String get token => _token;
  String get errorMessage => _errorMessage;

  // 🌟 មុខងារចុះឈ្មោះសមាជិក (🔑 FIXED: គាំទ្រទាំងការបញ្ជូនលេខទូរស័ព្ទ ៤ ខ្ទង់ស្មើគ្នា)
  Future<bool> register(
    String name,
    String email,
    String phone,
    String password,
  ) async {
    _isLoading = true;
    _errorMessage = '';
    Future.microtask(() => notifyListeners());

    try {
      final response = await Dio().post(
        '${ApiConstants.baseUrl}/register',
        // 🌟 បញ្ជូនទិន្នន័យទាំង ៤ ទៅកាន់ Laravel Controller ឱ្យចំទម្រង់
        data: {
          'name': name,
          'email': email,
          'phone': phone, // 👈 ចាក់លេខទូរស័ព្ទចូលទៅក្នុង Network Request Body
          'password': password,
        },
        options: Options(headers: {'Accept': 'application/json'}),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        if (response.data['token'] != null) {
          _token = response.data['token'];

          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('auth_token', _token);

          _user = UserModel.fromJson(response.data['user']);
          return true;
        }
      }
    } catch (e) {
      debugPrint('❌ REGISTER PROVIDER ERROR: $e');
      if (e is DioException && e.response != null) {
        // ចាប់យកសារកំហុសពិតប្រាកដ (ដូចជា៖ អ៊ីមែល ឬលេខទូរស័ព្ទមានគេប្រើរួចហើយ)
        _errorMessage =
            e.response?.data['message'] ??
            'Registration failed. Email or Phone might be taken.';
      } else {
        _errorMessage =
            'Connection refused. Please check your backend server IP.';
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return false;
  }

  // 🌟 មុខងារចូលប្រើប្រាស់គណនី (Login Pipeline)
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = '';
    Future.microtask(() => notifyListeners());

    try {
      final response = await Dio().post(
        '${ApiConstants.baseUrl}/login',
        data: {'email': email, 'password': password},
        options: Options(headers: {'Accept': 'application/json'}),
      );

      if (response.statusCode == 200 && response.data['token'] != null) {
        _token = response.data['token'];

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', _token);

        _user = UserModel.fromJson(response.data['user']);
        return true;
      }
    } catch (e) {
      debugPrint('❌ LOGIN PROVIDER ERROR: $e');
      if (e is DioException && e.response != null) {
        _errorMessage =
            e.response?.data['message'] ?? 'Invalid email or password.';
      } else {
        _errorMessage = 'Network error. Please try again.';
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return false;
  }

  // 🌟 មុខងារពិនិត្យមើលស្ថានភាពគណនីអូតូពេលបើក App (Check Auth Status)
  Future<void> checkAuthStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final savedToken = prefs.getString('auth_token');

    if (savedToken != null && savedToken.isNotEmpty) {
      _token = savedToken;
      try {
        final response = await Dio().get(
          '${ApiConstants.baseUrl}/user',
          options: Options(
            headers: {
              'Authorization': 'Bearer $_token',
              'Accept': 'application/json',
            },
          ),
        );

        if (response.statusCode == 200) {
          _user = UserModel.fromJson(response.data);
          notifyListeners();
        }
      } catch (e) {
        debugPrint('❌ CHECK AUTH ERROR: $e');
        await logout();
      }
    }
  }

  // 🌟 មុខងារចាកចេញពីគណនី (Logout Pipeline)
  Future<void> logout() async {
    try {
      await Dio().post(
        '${ApiConstants.baseUrl}/logout',
        options: Options(
          headers: {
            'Authorization': 'Bearer $_token',
            'Accept': 'application/json',
          },
        ),
      );
    } catch (e) {
      debugPrint('❌ LOGOUT SERVER SIDE ERROR (Silent Pass): $e');
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    _user = null;
    _token = '';
    notifyListeners();
  }
}
