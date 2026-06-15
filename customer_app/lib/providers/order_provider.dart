import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../services/api_service.dart';

class OrderProvider extends ChangeNotifier {
  List<OrderModel> _orders = [];
  OrderModel? _activeOrder;
  bool _isLoading = false;
  bool _isPlacing = false;
  String? _error;

  List<OrderModel> get orders => _orders;
  OrderModel? get activeOrder => _activeOrder;
  bool get isLoading => _isLoading;
  bool get isPlacing => _isPlacing;
  String? get error => _error;

  List<OrderModel> get activeOrders => _orders.where((o) => o.isActive).toList();
  List<OrderModel> get historyOrders => _orders.where((o) => !o.isActive).toList();

  Future<OrderModel?> placeOrder(Map<String, dynamic> data) async {
    _isPlacing = true; _error = null; notifyListeners();
    try {
      final res = await ApiService().post('/customer/orders', data: data);
      if (res['success'] == true) {
        final order = OrderModel.fromJson(res['data']);
        _orders.insert(0, order);
        _activeOrder = order;
        _isPlacing = false; notifyListeners();
        return order;
      }
      _error = res['message'];
    } catch (e) { _error = _parseError(e); }
    _isPlacing = false; notifyListeners();
    return null;
  }

  Future<void> loadOrders() async {
    _isLoading = true; notifyListeners();
    try {
      final res = await ApiService().get('/customer/orders');
      if (res['success'] == true) {
        _orders = (res['data'] as List).map((e) => OrderModel.fromJson(e)).toList();
      }
    } catch (e) { _error = e.toString(); }
    _isLoading = false; notifyListeners();
  }

  Future<OrderModel?> getOrderDetail(int id) async {
    try {
      final res = await ApiService().get('/customer/orders/$id');
      if (res['success'] == true) {
        final order = OrderModel.fromJson(res['data']);
        final idx = _orders.indexWhere((o) => o.id == id);
        if (idx != -1) _orders[idx] = order;
        if (_activeOrder?.id == id) _activeOrder = order;
        notifyListeners();
        return order;
      }
    } catch (_) {}
    return null;
  }

  Future<OrderModel?> trackOrder(int id) async {
    try {
      final res = await ApiService().get('/customer/orders/$id/track');
      if (res['success'] == true) {
        return OrderModel.fromJson({
          'id': id,
          'order_number': res['data']['order_number'],
          'status': res['data']['status'],
          'status_label': res['data']['status']['label'] ?? res['data']['status'],
          'status_color': '#F39C12',
          'type': 'delivery',
          'type_label': '',
          'subtotal': 0, 'delivery_fee': 0, 'total': 0,
          'is_paid': false,
          'created_at': DateTime.now().toIso8601String(),
          'status_logs': res['data']['status_logs'] ?? [],
        });
      }
    } catch (_) {}
    return null;
  }

  Future<bool> cancelOrder(int id, {String? reason}) async {
    try {
      final res = await ApiService().post('/customer/orders/$id/cancel', data: {
        if (reason != null) 'reason': reason,
      });
      if (res['success'] == true) {
        await loadOrders();
        return true;
      }
    } catch (_) {}
    return false;
  }

  Future<bool> submitReview(int orderId, {
    required double rating,
    int? foodRating,
    int? serviceRating,
    int? deliveryRating,
    String? comment,
  }) async {
    try {
      final res = await ApiService().post('/customer/orders/$orderId/review', data: {
        'rating': rating,
        if (foodRating != null) 'food_rating': foodRating,
        if (serviceRating != null) 'service_rating': serviceRating,
        if (deliveryRating != null) 'delivery_rating': deliveryRating,
        if (comment != null) 'comment': comment,
      });
      return res['success'] == true;
    } catch (_) { return false; }
  }

  void onOrderStatusChanged(int orderId, String newStatus) {
    final idx = _orders.indexWhere((o) => o.id == orderId);
    if (idx != -1) notifyListeners();
    if (_activeOrder?.id == orderId) notifyListeners();
  }

  String _parseError(dynamic e) => e.toString().replaceAll('Exception: ', '');
}
