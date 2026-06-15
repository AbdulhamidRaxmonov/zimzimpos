import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _user;
  RestaurantModel? _restaurant;
  bool _isLoading = false;
  String? _error;
  bool _isInitialized = false;

  UserModel? get user => _user;
  RestaurantModel? get restaurant => _restaurant;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _user != null;
  bool get isInitialized => _isInitialized;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstants.tokenKey);
    final userJson = prefs.getString(AppConstants.userKey);

    if (token != null && userJson != null) {
      try {
        _user = UserModel.fromJson(jsonDecode(userJson));
        final restJson = prefs.getString(AppConstants.restaurantKey);
        if (restJson != null) {
          _restaurant = RestaurantModel.fromJson(jsonDecode(restJson));
        }
        // Token haqiqiyligini tekshirish
        await refreshMe();
      } catch (_) {
        await logout();
      }
    }
    _isInitialized = true;
    notifyListeners();
  }

  Future<bool> login(String phone, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await ApiService.instance.post('/auth/login', data: {
        'phone': phone,
        'password': password,
      });

      if (res['success'] == true) {
        final token = res['data']['token'] as String;
        _user = UserModel.fromJson(res['data']['user']);

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(AppConstants.tokenKey, token);
        await prefs.setString(AppConstants.userKey, jsonEncode(_user!.toJson()));

        // Admin bo'lsa restoran ma'lumotlarini yuklash
        if (_user!.isAdmin && _user!.restaurantId != null) {
          await loadRestaurant(_user!.restaurantId!);
        }

        _isLoading = false;
        notifyListeners();
        return true;
      }

      _error = res['message'] ?? 'Kirish amalga oshmadi';
    } catch (e) {
      _error = _parseError(e);
    }

    _isLoading = false;
    notifyListeners();
    return false;
  }

  Future<void> refreshMe() async {
    try {
      final res = await ApiService.instance.get('/auth/me');
      if (res['success'] == true) {
        _user = UserModel.fromJson(res['data']);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(AppConstants.userKey, jsonEncode(_user!.toJson()));
      }
    } catch (_) {}
  }

  Future<void> loadRestaurant(int restaurantId) async {
    try {
      final res = await ApiService.instance.get('/admin/restaurants/$restaurantId');
      if (res['success'] == true) {
        _restaurant = RestaurantModel.fromJson(res['data']);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(AppConstants.restaurantKey, jsonEncode(res['data']));
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> logout() async {
    try {
      await ApiService.instance.post('/auth/logout');
    } catch (_) {}

    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    _user = null;
    _restaurant = null;
    notifyListeners();
  }

  String _parseError(dynamic e) {
    if (e is Exception) {
      return e.toString().replaceAll('Exception: ', '');
    }
    return 'Xatolik yuz berdi';
  }
}
