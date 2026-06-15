import 'package:flutter/foundation.dart';
import '../models/product_model.dart';
import '../services/api_service.dart';

class MenuProvider extends ChangeNotifier {
  List<CategoryModel> _categories = [];
  List<ProductModel> _products = [];
  ProductModel? _selectedProduct;
  bool _isLoading = false;
  String? _error;
  int _selectedCategoryId = -1;

  List<CategoryModel> get categories => _categories;
  List<ProductModel> get products => _products;
  ProductModel? get selectedProduct => _selectedProduct;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get selectedCategoryId => _selectedCategoryId;

  List<ProductModel> get filteredProducts {
    if (_selectedCategoryId == -1) return _products;
    return _products.where((p) => p.category?.id == _selectedCategoryId).toList();
  }

  Future<void> loadCategories() async {
    _isLoading = true;
    notifyListeners();
    try {
      final res = await ApiService.instance.get('/admin/categories');
      if (res['success'] == true) {
        _categories = (res['data'] as List).map((e) => CategoryModel.fromJson(e)).toList();
      }
    } catch (e) {
      _error = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadProducts({int? categoryId, String? search}) async {
    _isLoading = true;
    notifyListeners();
    try {
      final params = <String, dynamic>{'per_page': 50};
      if (categoryId != null) params['category_id'] = categoryId;
      if (search != null && search.isNotEmpty) params['search'] = search;

      final res = await ApiService.instance.get('/admin/products', params: params);
      if (res['success'] == true) {
        _products = (res['data'] as List).map((e) => ProductModel.fromJson(e)).toList();
      }
    } catch (e) {
      _error = e.toString();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> createProduct(Map<String, dynamic> data) async {
    try {
      final res = await ApiService.instance.post('/admin/products', data: data);
      if (res['success'] == true) {
        _products.insert(0, ProductModel.fromJson(res['data']));
        notifyListeners();
        return true;
      }
    } catch (_) {}
    return false;
  }

  Future<bool> updateProduct(int id, Map<String, dynamic> data) async {
    try {
      final res = await ApiService.instance.put('/admin/products/$id', data: data);
      if (res['success'] == true) {
        final index = _products.indexWhere((p) => p.id == id);
        if (index != -1) {
          _products[index] = ProductModel.fromJson(res['data']);
          notifyListeners();
        }
        return true;
      }
    } catch (_) {}
    return false;
  }

  Future<bool> toggleAvailability(int id) async {
    try {
      final res = await ApiService.instance.patch('/admin/products/$id/availability');
      if (res['success'] == true) {
        final index = _products.indexWhere((p) => p.id == id);
        if (index != -1) {
          notifyListeners();
        }
        return true;
      }
    } catch (_) {}
    return false;
  }

  Future<bool> deleteProduct(int id) async {
    try {
      final res = await ApiService.instance.delete('/admin/products/$id');
      if (res['success'] == true) {
        _products.removeWhere((p) => p.id == id);
        notifyListeners();
        return true;
      }
    } catch (_) {}
    return false;
  }

  Future<bool> createCategory(Map<String, dynamic> data) async {
    try {
      final res = await ApiService.instance.post('/admin/categories', data: data);
      if (res['success'] == true) {
        _categories.add(CategoryModel.fromJson(res['data']));
        notifyListeners();
        return true;
      }
    } catch (_) {}
    return false;
  }

  void selectCategory(int id) {
    _selectedCategoryId = id;
    notifyListeners();
  }

  void selectProduct(ProductModel? product) {
    _selectedProduct = product;
    notifyListeners();
  }
}
