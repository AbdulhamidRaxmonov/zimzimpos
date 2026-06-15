import 'package:flutter/foundation.dart';
import '../models/order_model.dart';
import '../services/api_service.dart';

class OrderProvider extends ChangeNotifier {
  List<OrderModel> _liveOrders = [];
  List<OrderModel> _orders = [];
  OrderModel? _selectedOrder;
  bool _isLoading = false;
  String? _error;
  Map<String, dynamic> _dailyStats = {};
  String _filterStatus = '';
  String _filterType = '';

  List<OrderModel> get liveOrders => _liveOrders;
  List<OrderModel> get orders => _orders;
  OrderModel? get selectedOrder => _selectedOrder;
  bool get isLoading => _isLoading;
  String? get error => _error;
  Map<String, dynamic> get dailyStats => _dailyStats;
  String get filterStatus => _filterStatus;

  // Status bo'yicha guruhlash
  List<OrderModel> get pendingOrders =>
      _liveOrders.where((o) => o.status == 'pending').toList();
  List<OrderModel> get confirmedOrders =>
      _liveOrders.where((o) => o.status == 'confirmed').toList();
  List<OrderModel> get cookingOrders =>
      _liveOrders.where((o) => o.status == 'cooking').toList();
  List<OrderModel> get readyOrders =>
      _liveOrders.where((o) => o.status == 'ready').toList();
  List<OrderModel> get deliveringOrders =>
      _liveOrders.where((o) => o.status == 'delivering').toList();

  Future<void> loadLiveOrders() async {
    try {
      final res = await ApiService.instance.get('/admin/orders/live');
      if (res['success'] == true) {
        _liveOrders = (res['data'] as List)
            .map((e) => OrderModel.fromJson(e))
            .toList();
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
    }
  }

  Future<void> loadOrders({String? status, String? type, String? date, int page = 1}) async {
    _isLoading = true;
    notifyListeners();

    try {
      final params = <String, dynamic>{'page': page};
      if (status != null && status.isNotEmpty) params['status'] = status;
      if (type != null && type.isNotEmpty) params['type'] = type;
      if (date != null && date.isNotEmpty) params['date'] = date;

      final res = await ApiService.instance.get('/admin/orders', params: params);
      if (res['success'] == true) {
        if (page == 1) {
          _orders = (res['data'] as List).map((e) => OrderModel.fromJson(e)).toList();
        } else {
          _orders.addAll((res['data'] as List).map((e) => OrderModel.fromJson(e)));
        }
      }
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> loadOrderDetail(int orderId) async {
    try {
      final res = await ApiService.instance.get('/admin/orders/$orderId');
      if (res['success'] == true) {
        _selectedOrder = OrderModel.fromJson(res['data']);
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
    }
  }

  Future<bool> updateOrderStatus(int orderId, String status, {String? notes}) async {
    try {
      final res = await ApiService.instance.patch('/admin/orders/$orderId/status', data: {
        'status': status,
        if (notes != null) 'notes': notes,
      });
      if (res['success'] == true) {
        final updated = OrderModel.fromJson(res['data']);
        // Live orders yangilash
        final liveIndex = _liveOrders.indexWhere((o) => o.id == orderId);
        if (liveIndex != -1) {
          _liveOrders[liveIndex] = updated;
        }
        if (_selectedOrder?.id == orderId) {
          _selectedOrder = updated;
        }
        notifyListeners();
        return true;
      }
    } catch (e) {
      _error = e.toString();
    }
    return false;
  }

  Future<bool> assignCourier(int orderId, int courierId) async {
    try {
      final res = await ApiService.instance.patch(
        '/admin/orders/$orderId/assign-courier',
        data: {'courier_id': courierId},
      );
      return res['success'] == true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> cancelOrder(int orderId, {String? reason}) async {
    try {
      final res = await ApiService.instance.patch('/admin/orders/$orderId/cancel', data: {
        if (reason != null) 'reason': reason,
      });
      if (res['success'] == true) {
        _liveOrders.removeWhere((o) => o.id == orderId);
        notifyListeners();
        return true;
      }
    } catch (_) {}
    return false;
  }

  Future<void> loadDailyStats({String? date}) async {
    try {
      final params = <String, dynamic>{};
      if (date != null) params['date'] = date;
      final res = await ApiService.instance.get('/admin/reports/daily', params: params);
      if (res['success'] == true) {
        _dailyStats = res['data'];
        notifyListeners();
      }
    } catch (_) {}
  }

  // Real-time update (WebSocket callback)
  void onNewOrder(Map<String, dynamic> data) {
    loadLiveOrders();
    notifyListeners();
  }

  void onOrderStatusChange(Map<String, dynamic> data) {
    final orderId = data['order_id'];
    final newStatus = data['status'];
    final index = _liveOrders.indexWhere((o) => o.id == orderId);
    if (index != -1) {
      if (['completed', 'cancelled'].contains(newStatus)) {
        _liveOrders.removeAt(index);
      }
    }
    notifyListeners();
  }

  void setFilter(String status) {
    _filterStatus = status;
    notifyListeners();
  }

  void selectOrder(OrderModel? order) {
    _selectedOrder = order;
    notifyListeners();
  }
}
