import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../services/api_service.dart';

class MenuProvider extends ChangeNotifier {
  List<RestaurantModel> _restaurants = [];
  RestaurantModel? _selectedRestaurant;
  List<CategoryModel> _categories = [];
  List<ProductModel> _popularProducts = [];
  bool _isLoading = false;
  bool _isMenuLoading = false;
  String? _error;
  int _selectedCategoryIndex = 0;

  List<RestaurantModel> get restaurants => _restaurants;
  RestaurantModel? get selectedRestaurant => _selectedRestaurant;
  List<CategoryModel> get categories => _categories;
  List<ProductModel> get popularProducts => _popularProducts;
  bool get isLoading => _isLoading;
  bool get isMenuLoading => _isMenuLoading;
  String? get error => _error;
  int get selectedCategoryIndex => _selectedCategoryIndex;

  CategoryModel? get selectedCategory =>
    _categories.isNotEmpty && _selectedCategoryIndex < _categories.length
        ? _categories[_selectedCategoryIndex] : null;

  List<ProductModel> get currentProducts => selectedCategory?.products ?? [];

  Future<void> loadRestaurants({String? search}) async {
    _isLoading = true; notifyListeners();
    try {
      final params = <String, dynamic>{};
      if (search != null && search.isNotEmpty) params['search'] = search;
      final res = await ApiService().get('/public/restaurants', params: params);
      if (res['success'] == true) {
        _restaurants = (res['data'] as List).map((e) => RestaurantModel.fromJson(e)).toList();
      }
    } catch (e) { _error = e.toString(); }
    _isLoading = false; notifyListeners();
  }

  Future<void> loadMenu(RestaurantModel restaurant) async {
    _selectedRestaurant = restaurant;
    _selectedCategoryIndex = 0;
    _isMenuLoading = true; notifyListeners();
    try {
      final res = await ApiService().get('/public/restaurants/${restaurant.id}');
      if (res['success'] == true) {
        _selectedRestaurant = RestaurantModel.fromJson(res['data']['restaurant']);
        _categories = (res['data']['categories'] as List).map((e) => CategoryModel.fromJson(e)).toList();
      }
      // Popular
      final popRes = await ApiService().get('/public/restaurants/${restaurant.id}/popular');
      if (popRes['success'] == true) {
        _popularProducts = (popRes['data'] as List).map((e) => ProductModel.fromJson(e)).toList();
      }
    } catch (e) { _error = e.toString(); }
    _isMenuLoading = false; notifyListeners();
  }

  Future<void> loadTableMenu(String qrCode) async {
    _isMenuLoading = true; notifyListeners();
    try {
      final res = await ApiService().get('/public/tables/$qrCode/menu');
      if (res['success'] == true) {
        _selectedRestaurant = RestaurantModel.fromJson(res['data']['restaurant']);
        _categories = (res['data']['categories'] as List).map((e) => CategoryModel.fromJson(e)).toList();
      }
    } catch (e) { _error = e.toString(); }
    _isMenuLoading = false; notifyListeners();
  }

  Future<List<ProductModel>> searchProducts(int restaurantId, String query) async {
    try {
      final res = await ApiService().get('/public/search', params: {'q': query, 'restaurant_id': restaurantId});
      if (res['success'] == true) {
        return (res['data'] as List).map((e) => ProductModel.fromJson(e)).toList();
      }
    } catch (_) {}
    return [];
  }

  void selectCategory(int index) {
    _selectedCategoryIndex = index;
    notifyListeners();
  }
}
