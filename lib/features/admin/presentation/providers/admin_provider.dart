import 'package:flutter/material.dart';
import 'package:hotel_frontend/features/admin/data/admin_service.dart';

class AdminProvider extends ChangeNotifier {
  final AdminService _service = AdminService();
  Map<String, dynamic>? _dashboardData;
  bool _isLoading = false;
  String _errorMessage = '';

  Map<String, dynamic>? get dashboardData => _dashboardData;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  Future<void> fetchDashboardStats() async {
    _isLoading = true;
    _errorMessage = '';
    // កុំទាន់អាលលុប data ចាស់ចោល ការពារកុំឱ្យគាំងអេក្រង់សរភ្លាមៗ
    Future.microtask(() => notifyListeners());

    try {
      final data = await _service.getDashboardStats();
      if (data != null && data['success'] == true) {
        _dashboardData = data;
      } else {
        _errorMessage = 'Failed to load live state statistics.';
      }
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('❌ PROVIDER FETCH DASHBOARD ERROR: $e');
    } finally {
      // 🔑 ចំណុចស្លាប់រស់៖ ទោះបីជា Network យឺត ឬមាន Error ក៏ត្រូវតែបង្ខំឱ្យឈប់វិល (false) ដាច់ខាត!
      _isLoading = false;
      notifyListeners();
    }
  }
}
