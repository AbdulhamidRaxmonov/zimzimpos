// ─────────────────────────────────────────
// User
// ─────────────────────────────────────────
class WorkerUser {
  final int id;
  final String name, phone, role, roleLabel;
  final int? restaurantId;
  final bool isActive;

  const WorkerUser({
    required this.id, required this.name, required this.phone,
    required this.role, required this.roleLabel,
    this.restaurantId, required this.isActive,
  });

  factory WorkerUser.fromJson(Map<String, dynamic> j) => WorkerUser(
    id: j['id'], name: j['name'], phone: j['phone'],
    role: j['role'], roleLabel: j['role_label'] ?? j['role'],
    restaurantId: j['restaurant_id'], isActive: j['is_active'] ?? true,
  );

  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 'phone': phone,
    'role': role, 'role_label': roleLabel,
    'restaurant_id': restaurantId, 'is_active': isActive,
  };

  bool get isWaiter  => role == 'waiter';
  bool get isChef    => role == 'chef';
  bool get isCourier => role == 'courier';
  bool get isCashier => role == 'cashier';
}

// ─────────────────────────────────────────
// Order
// ─────────────────────────────────────────
class WorkerOrder {
  final int id;
  final String orderNumber, type, typeLabel, status, statusLabel, statusColor;
  final double subtotal, total;
  final String? notes, deliveryAddress;
  final int personsCount;
  final DateTime createdAt;
  final TableInfo? table;
  final CustomerInfo? customer;
  final StaffInfo? waiter;
  final StaffInfo? courier;
  final List<WorkerOrderItem> items;

  const WorkerOrder({
    required this.id, required this.orderNumber,
    required this.type, required this.typeLabel,
    required this.status, required this.statusLabel, required this.statusColor,
    required this.subtotal, required this.total,
    this.notes, this.deliveryAddress,
    required this.personsCount, required this.createdAt,
    this.table, this.customer, this.waiter, this.courier,
    this.items = const [],
  });

  factory WorkerOrder.fromJson(Map<String, dynamic> j) => WorkerOrder(
    id: j['id'], orderNumber: j['order_number'],
    type: j['type'], typeLabel: j['type_label'] ?? j['type'],
    status: j['status'], statusLabel: j['status_label'] ?? j['status'],
    statusColor: j['status_color'] ?? '#F39C12',
    subtotal: (j['subtotal'] ?? 0).toDouble(),
    total: (j['total'] ?? 0).toDouble(),
    notes: j['notes'], deliveryAddress: j['delivery_address'],
    personsCount: j['persons_count'] ?? 1,
    createdAt: DateTime.parse(j['created_at']),
    table:    j['table']    != null ? TableInfo.fromJson(j['table']) : null,
    customer: j['customer'] != null ? CustomerInfo.fromJson(j['customer']) : null,
    waiter:   j['waiter']   != null ? StaffInfo.fromJson(j['waiter']) : null,
    courier:  j['courier']  != null ? StaffInfo.fromJson(j['courier']) : null,
    items: (j['items'] as List? ?? []).map((e) => WorkerOrderItem.fromJson(e)).toList(),
  );

  bool get isActive       => !['completed', 'cancelled'].contains(status);
  bool get isDineIn       => type == 'dine_in';
  bool get isDelivery     => type == 'delivery';
  bool get allItemsReady  => items.isNotEmpty && items.every((i) => i.isReady);
  int  get readyCount     => items.where((i) => i.isReady).length;

  Duration get waitTime => DateTime.now().difference(createdAt);

  String get waitLabel {
    final m = waitTime.inMinutes;
    if (m < 1) return 'Hozir';
    if (m < 60) return '$m daq';
    return '${waitTime.inHours}s ${m % 60}d';
  }
}

class WorkerOrderItem {
  final int id;
  final int? productId;
  final String productName;
  final String? productImage, notes;
  final int quantity;
  final double unitPrice, totalPrice;
  bool isReady;

  WorkerOrderItem({
    required this.id, this.productId, required this.productName,
    this.productImage, this.notes, required this.quantity,
    required this.unitPrice, required this.totalPrice, required this.isReady,
  });

  factory WorkerOrderItem.fromJson(Map<String, dynamic> j) => WorkerOrderItem(
    id: j['id'], productId: j['product_id'],
    productName: j['product_name'], productImage: j['product_image'],
    notes: j['notes'], quantity: j['quantity'],
    unitPrice: (j['unit_price'] ?? 0).toDouble(),
    totalPrice: (j['total_price'] ?? 0).toDouble(),
    isReady: j['is_ready'] ?? false,
  );
}

class TableInfo {
  final int id, number;
  final String? name;
  const TableInfo({required this.id, required this.number, this.name});
  factory TableInfo.fromJson(Map<String, dynamic> j) =>
      TableInfo(id: j['id'], number: j['number'], name: j['name']);
  String get label => name ?? 'Stol $number';
}

class CustomerInfo {
  final int id;
  final String name;
  final String? phone;
  const CustomerInfo({required this.id, required this.name, this.phone});
  factory CustomerInfo.fromJson(Map<String, dynamic> j) =>
      CustomerInfo(id: j['id'], name: j['name'], phone: j['phone']);
}

class StaffInfo {
  final int id;
  final String name;
  const StaffInfo({required this.id, required this.name});
  factory StaffInfo.fromJson(Map<String, dynamic> j) =>
      StaffInfo(id: j['id'], name: j['name']);
}

// ─────────────────────────────────────────
// Table (for Waiter)
// ─────────────────────────────────────────
class WorkerTable {
  final int id, number, capacity, floor;
  final String name, status, statusLabel, statusColor, qrCode;
  final bool isActive;
  final ActiveOrder? activeOrder;

  const WorkerTable({
    required this.id, required this.number, required this.capacity,
    required this.floor, required this.name, required this.status,
    required this.statusLabel, required this.statusColor,
    required this.qrCode, required this.isActive, this.activeOrder,
  });

  factory WorkerTable.fromJson(Map<String, dynamic> j) => WorkerTable(
    id: j['id'], number: j['number'], capacity: j['capacity'] ?? 4,
    floor: j['floor'] ?? 1,
    name: j['name'] ?? 'Stol ${j['number']}',
    status: j['status'],
    statusLabel: j['status_label'] ?? j['status'],
    statusColor: j['status_color'] ?? '#4CAF50',
    qrCode: j['qr_code'] ?? '',
    isActive: j['is_active'] ?? true,
    activeOrder: j['active_order'] != null ? ActiveOrder.fromJson(j['active_order']) : null,
  );

  bool get isAvailable => status == 'available';
  bool get isOccupied  => status == 'occupied';
}

class ActiveOrder {
  final int id, itemsCount;
  final String orderNumber, status;
  final double total;
  final DateTime createdAt;

  const ActiveOrder({
    required this.id, required this.orderNumber, required this.status,
    required this.total, required this.itemsCount, required this.createdAt,
  });

  factory ActiveOrder.fromJson(Map<String, dynamic> j) => ActiveOrder(
    id: j['id'], orderNumber: j['order_number'],
    status: j['status'], total: (j['total'] ?? 0).toDouble(),
    itemsCount: j['items_count'] ?? 0,
    createdAt: DateTime.parse(j['created_at']),
  );

  Duration get waitTime => DateTime.now().difference(createdAt);
}
