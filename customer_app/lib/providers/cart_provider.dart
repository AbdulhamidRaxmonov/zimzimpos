import 'package:flutter/foundation.dart';
import '../models/models.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];
  int? _restaurantId;
  String? _restaurantName;
  String _orderType = 'dine_in';
  int? _tableId;
  String? _qrCode;
  String? _deliveryAddress;
  double? _deliveryLat, _deliveryLng;
  String _paymentMethod = 'cash';
  String? _notes;

  List<CartItem> get items => _items;
  int? get restaurantId => _restaurantId;
  String? get restaurantName => _restaurantName;
  String get orderType => _orderType;
  int? get tableId => _tableId;
  String? get qrCode => _qrCode;
  String? get deliveryAddress => _deliveryAddress;
  String get paymentMethod => _paymentMethod;
  String? get notes => _notes;

  bool get isEmpty => _items.isEmpty;
  int get itemCount => _items.fold(0, (sum, i) => sum + i.quantity);

  double get subtotal => _items.fold(0, (sum, i) => sum + i.total);
  double get total => subtotal;

  void setOrderType(String type) { _orderType = type; notifyListeners(); }
  void setTableId(int? id) { _tableId = id; notifyListeners(); }
  void setQrCode(String? code) { _qrCode = code; }
  void setPaymentMethod(String method) { _paymentMethod = method; notifyListeners(); }
  void setNotes(String? n) { _notes = n; notifyListeners(); }
  void setDeliveryAddress(String addr, {double? lat, double? lng}) {
    _deliveryAddress = addr; _deliveryLat = lat; _deliveryLng = lng; notifyListeners();
  }

  void addItem(ProductModel product, {int qty = 1, List<ModifierModel> modifiers = const [], String? notes}) {
    // Boshqa restoran bo'lsa clear
    if (_restaurantId != null && _restaurantId != product.categoryId) {
      // restaurantId match qilinadi, bu yerda skip
    }

    // Mavjud itemni tekshirish (bir xil modifier bilan)
    final existingIdx = _items.indexWhere((i) =>
      i.product.id == product.id &&
      i.selectedModifiers.map((m) => m.id).toSet().containsAll(modifiers.map((m) => m.id)) &&
      modifiers.map((m) => m.id).toSet().containsAll(i.selectedModifiers.map((m) => m.id))
    );

    if (existingIdx != -1) {
      _items[existingIdx] = _items[existingIdx].copyWith(
        quantity: _items[existingIdx].quantity + qty,
      );
    } else {
      _items.add(CartItem(product: product, quantity: qty, selectedModifiers: modifiers, notes: notes));
    }
    notifyListeners();
  }

  void removeItem(int idx) {
    _items.removeAt(idx);
    if (_items.isEmpty) _restaurantId = null;
    notifyListeners();
  }

  void updateQty(int idx, int qty) {
    if (qty <= 0) {
      removeItem(idx);
      return;
    }
    _items[idx] = _items[idx].copyWith(quantity: qty);
    notifyListeners();
  }

  void setRestaurant(int id, String name) {
    if (_restaurantId != id && _items.isNotEmpty) {
      _items.clear();
    }
    _restaurantId = id;
    _restaurantName = name;
    notifyListeners();
  }

  void clear() {
    _items.clear();
    _restaurantId = null;
    _restaurantName = null;
    _tableId = null;
    _qrCode = null;
    _deliveryAddress = null;
    _notes = null;
    notifyListeners();
  }

  Map<String, dynamic> toOrderData() => {
    'restaurant_id': _restaurantId,
    'type': _orderType,
    'items': _items.map((i) => {
      'product_id': i.product.id,
      'quantity': i.quantity,
      'modifiers': i.selectedModifiers.map((m) => m.id).toList(),
      if (i.notes != null) 'notes': i.notes,
    }).toList(),
    if (_tableId != null) 'table_id': _tableId,
    if (_deliveryAddress != null) 'delivery_address': _deliveryAddress,
    if (_deliveryLat != null) 'delivery_latitude': _deliveryLat,
    if (_deliveryLng != null) 'delivery_longitude': _deliveryLng,
    'payment_method': _paymentMethod,
    if (_notes != null) 'notes': _notes,
  };
}
