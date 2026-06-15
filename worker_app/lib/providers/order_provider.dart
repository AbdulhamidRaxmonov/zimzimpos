import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../services/api_service.dart';

enum WorkerRole { waiter, chef, courier, cashier }

class WorkerOrderProvider extends ChangeNotifier {
  List<WorkerOrder> _orders = [];
  WorkerOrder? _selectedOrder;
  bool _isLoading = false;
  bool _isActionLoading = false;
  String? _error;
  String? _successMessage;

  List<WorkerOrder> get orders => _orders;
  WorkerOrder? get selectedOrder => _selectedOrder;
  bool get isLoading => _isLoading;
  bool get isActionLoading => _isActionLoading;
  String? get error => _error;
  String? get successMessage => _successMessage;

  // ──────── WAITER ────────
  Future<void> loadWaiterOrders() async {
    _isLoading = true; notifyListeners();
    try {
      final res = await ApiService().get('/waiter/orders/all');
      if (res['success'] == true) {
        _orders = (res['data'] as List).map((e) => WorkerOrder.fromJson(e)).toList();
      }
    } catch (e) { _error = e.toString(); }
    _isLoading = false; notifyListeners();
  }

  Future<WorkerOrder?> createTableOrder({
    required int tableId,
    required int personsCount,
    required List<Map<String, dynamic>> items,
    String? notes,
  }) async {
    _isActionLoading = true; notifyListeners();
    try {
      final res = await ApiService().post('/waiter/orders', data: {
        'table_id': tableId,
        'persons_count': personsCount,
        'items': items,
        if (notes != null) 'notes': notes,
      });
      if (res['success'] == true) {
        final order = WorkerOrder.fromJson(res['data']);
        _orders.insert(0, order);
        _successMessage = "Zakaz yaratildi: #${order.orderNumber}";
        _isActionLoading = false; notifyListeners();
        return order;
      }
      _error = res['message'];
    } catch (e) { _error = e.toString(); }
    _isActionLoading = false; notifyListeners();
    return null;
  }

  Future<bool> addItemsToOrder(int orderId, List<Map<String, dynamic>> items) async {
    _isActionLoading = true; notifyListeners();
    try {
      final res = await ApiService().post('/waiter/orders/$orderId/items', data: {'items': items});
      if (res['success'] == true) {
        await loadWaiterOrders();
        _successMessage = 'Mahsulotlar qo\'shildi';
        _isActionLoading = false; notifyListeners();
        return true;
      }
    } catch (_) {}
    _isActionLoading = false; notifyListeners();
    return false;
  }

  Future<bool> checkout(int orderId, String paymentMethod) async {
    _isActionLoading = true; notifyListeners();
    try {
      final res = await ApiService().post('/waiter/orders/$orderId/checkout', data: {
        'payment_method': paymentMethod,
      });
      if (res['success'] == true) {
        _orders.removeWhere((o) => o.id == orderId);
        if (_selectedOrder?.id == orderId) _selectedOrder = null;
        _successMessage = 'To\'lov qabul qilindi';
        _isActionLoading = false; notifyListeners();
        return true;
      }
    } catch (_) {}
    _isActionLoading = false; notifyListeners();
    return false;
  }

  // ──────── KITCHEN ────────
  Future<void> loadKitchenQueue() async {
    _isLoading = true; notifyListeners();
    try {
      final res = await ApiService().get('/kitchen/queue');
      if (res['success'] == true) {
        _orders = (res['data'] as List).map((e) => WorkerOrder.fromJson(e)).toList();
      }
    } catch (e) { _error = e.toString(); }
    _isLoading = false; notifyListeners();
  }

  Future<bool> startCooking(int orderId) async {
    _isActionLoading = true; notifyListeners();
    try {
      final res = await ApiService().post('/kitchen/orders/$orderId/start-cooking');
      if (res['success'] == true) {
        _updateOrderStatus(orderId, 'cooking');
        _successMessage = 'Tayyorlash boshlandi';
        _isActionLoading = false; notifyListeners();
        return true;
      }
    } catch (_) {}
    _isActionLoading = false; notifyListeners();
    return false;
  }

  Future<bool> markOrderReady(int orderId) async {
    _isActionLoading = true; notifyListeners();
    try {
      final res = await ApiService().post('/kitchen/orders/$orderId/mark-ready');
      if (res['success'] == true) {
        _orders.removeWhere((o) => o.id == orderId);
        if (_selectedOrder?.id == orderId) _selectedOrder = null;
        _successMessage = 'Zakaz tayyor! Ofitsiant xabardor qilindi';
        _isActionLoading = false; notifyListeners();
        return true;
      }
    } catch (_) {}
    _isActionLoading = false; notifyListeners();
    return false;
  }

  Future<bool> markItemReady(int orderId, int itemId) async {
    try {
      final res = await ApiService().post('/kitchen/items/$itemId/ready');
      if (res['success'] == true) {
        // Local update
        final orderIdx = _orders.indexWhere((o) => o.id == orderId);
        if (orderIdx != -1) {
          final itemIdx = _orders[orderIdx].items.indexWhere((i) => i.id == itemId);
          if (itemIdx != -1) {
            _orders[orderIdx].items[itemIdx].isReady = true;
          }
        }
        // Selected order ham
        if (_selectedOrder?.id == orderId) {
          final itemIdx = _selectedOrder!.items.indexWhere((i) => i.id == itemId);
          if (itemIdx != -1) _selectedOrder!.items[itemIdx].isReady = true;
        }
        notifyListeners();
        return true;
      }
    } catch (_) {}
    return false;
  }

  // ──────── COURIER ────────
  Future<void> loadDeliveries() async {
    _isLoading = true; notifyListeners();
    try {
      final res = await ApiService().get('/courier/deliveries');
      if (res['success'] == true) {
        _orders = (res['data'] as List).map((e) => WorkerOrder.fromJson(e)).toList();
      }
    } catch (e) { _error = e.toString(); }
    _isLoading = false; notifyListeners();
  }

  Future<bool> pickupOrder(int orderId) async {
    _isActionLoading = true; notifyListeners();
    try {
      final res = await ApiService().patch('/courier/orders/$orderId/picked-up');
      if (res['success'] == true) {
        _updateOrderStatus(orderId, 'delivering');
        _successMessage = 'Zakaz olib ketildi';
        _isActionLoading = false; notifyListeners();
        return true;
      }
    } catch (_) {}
    _isActionLoading = false; notifyListeners();
    return false;
  }

  Future<bool> markDelivered(int orderId) async {
    _isActionLoading = true; notifyListeners();
    try {
      final res = await ApiService().patch('/courier/orders/$orderId/delivered');
      if (res['success'] == true) {
        _orders.removeWhere((o) => o.id == orderId);
        if (_selectedOrder?.id == orderId) _selectedOrder = null;
        _successMessage = 'Zakaz yetkazildi!';
        _isActionLoading = false; notifyListeners();
        return true;
      }
    } catch (_) {}
    _isActionLoading = false; notifyListeners();
    return false;
  }

  // ──────── Helpers ────────
  void _updateOrderStatus(int orderId, String status) {
    final idx = _orders.indexWhere((o) => o.id == orderId);
    if (idx != -1) {
      final o = _orders[idx];
      _orders[idx] = WorkerOrder.fromJson({
        'id': o.id, 'order_number': o.orderNumber,
        'type': o.type, 'type_label': o.typeLabel,
        'status': status, 'status_label': status, 'status_color': o.statusColor,
        'subtotal': o.subtotal, 'total': o.total,
        'persons_count': o.personsCount,
        'created_at': o.createdAt.toIso8601String(),
        'items': o.items.map((i) => {
          'id': i.id, 'product_name': i.productName,
          'quantity': i.quantity, 'unit_price': i.unitPrice,
          'total_price': i.totalPrice, 'is_ready': i.isReady,
        }).toList(),
      });
    }
  }

  void selectOrder(WorkerOrder? order) {
    _selectedOrder = order;
    notifyListeners();
  }

  void clearMessages() {
    _error = null;
    _successMessage = null;
    notifyListeners();
  }

  // Real-time yangilanish
  void onNewOrder(Map<String, dynamic> data) { notifyListeners(); }
  void onOrderStatusChanged(Map<String, dynamic> data) {
    final id = data['order_id'];
    final status = data['status'];
    if (['completed', 'cancelled'].contains(status)) {
      _orders.removeWhere((o) => o.id == id);
      notifyListeners();
    }
  }
}
