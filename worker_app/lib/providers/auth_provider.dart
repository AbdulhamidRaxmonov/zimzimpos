import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';
import '../models/models.dart';
import '../services/api_service.dart';

class WorkerAuthProvider extends ChangeNotifier {
  WorkerUser? _user;
  bool _isLoading = false;
  bool _isInit = false;
  String? _error;

  WorkerUser? get user => _user;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _user != null;
  bool get isInit => _isInit;
  String? get error => _error;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstants.tokenKey);
    final userJson = prefs.getString(AppConstants.userKey);
    if (token != null && userJson != null) {
      try {
        final data = jsonDecode(userJson);
        _user = WorkerUser.fromJson(data);
        // Staff rolini tekshirish
        if (_user!.role == 'customer') {
          await _clearSession();
        }
      } catch (_) { await _clearSession(); }
    }
    _isInit = true;
    notifyListeners();
  }

  Future<bool> login(String phone, String password) async {
    _isLoading = true; _error = null; notifyListeners();
    try {
      final res = await ApiService().post('/auth/login', data: {
        'phone': phone, 'password': password,
      });
      if (res['success'] == true) {
        final user = WorkerUser.fromJson(res['data']['user']);
        // Faqat staff rollar
        if (user.role == 'customer') {
          _error = 'Bu ilova faqat xodimlar uchun';
          _isLoading = false; notifyListeners();
          return false;
        }
        _user = user;
        final token = res['data']['token'] as String;
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(AppConstants.tokenKey, token);
        await prefs.setString(AppConstants.userKey, jsonEncode(user.toJson()));
        _isLoading = false; notifyListeners();
        return true;
      }
      _error = res['message'] ?? 'Kirish amalga oshmadi';
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
    }
    _isLoading = false; notifyListeners();
    return false;
  }

  Future<void> logout() async {
    try { await ApiService().post('/auth/logout'); } catch (_) {}
    await _clearSession();
  }

  Future<void> _clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    _user = null;
    notifyListeners();
  }
}
