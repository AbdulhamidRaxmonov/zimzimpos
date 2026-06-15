import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';
import '../models/models.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _user;
  bool _isLoading = false;
  bool _isInit = false;
  String? _error;

  UserModel? get user => _user;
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
        _user = UserModel.fromJson(jsonDecode(userJson));
      } catch (_) {}
    }
    _isInit = true;
    notifyListeners();
  }

  Future<bool> register(String name, String phone, String password) async {
    _isLoading = true; _error = null; notifyListeners();
    try {
      final res = await ApiService().post('/auth/register', data: {
        'name': name, 'phone': phone, 'password': password, 'password_confirmation': password,
      });
      if (res['success'] == true) {
        await _saveSession(res);
        _isLoading = false; notifyListeners();
        return true;
      }
      _error = res['message'];
    } catch (e) { _error = _parseError(e); }
    _isLoading = false; notifyListeners();
    return false;
  }

  Future<bool> login(String phone, String password) async {
    _isLoading = true; _error = null; notifyListeners();
    try {
      final res = await ApiService().post('/auth/login', data: {'phone': phone, 'password': password});
      if (res['success'] == true) {
        await _saveSession(res);
        _isLoading = false; notifyListeners();
        return true;
      }
      _error = res['message'];
    } catch (e) { _error = _parseError(e); }
    _isLoading = false; notifyListeners();
    return false;
  }

  Future<void> logout() async {
    try { await ApiService().post('/auth/logout'); } catch (_) {}
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    _user = null;
    notifyListeners();
  }

  Future<void> updateProfile(String name, {String? email}) async {
    try {
      final res = await ApiService().put('/auth/profile', data: {'name': name, if (email != null) 'email': email});
      if (res['success'] == true) {
        _user = UserModel.fromJson(res['data']);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(AppConstants.userKey, jsonEncode(_user!.toJson()));
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> _saveSession(Map<String, dynamic> res) async {
    _user = UserModel.fromJson(res['data']['user']);
    final token = res['data']['token'] as String;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.tokenKey, token);
    await prefs.setString(AppConstants.userKey, jsonEncode(_user!.toJson()));
  }

  String _parseError(dynamic e) => e.toString().replaceAll('Exception: ', '');
}
