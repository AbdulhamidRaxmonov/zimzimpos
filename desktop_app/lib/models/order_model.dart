class OrderModel {
  final int id;
  final String orderNumber;
  final String type;
  final String typeLabel;
  final String status;
  final String statusLabel;
  final String statusColor;
  final double subtotal;
  final double deliveryFee;
  final double discountAmount;
  final double taxAmount;
  final double serviceCharge;
  final double total;
  final String? paymentMethod;
  final String? paymentStatus;
  final bool isPaid;
  final String? notes;
  final String? deliveryAddress;
  final int personsCount;
  final DateTime createdAt;
  final DateTime updatedAt;
  final CustomerInfo? customer;
  final StaffInfo? waiter;
  final StaffInfo? courier;
  final TableInfo? table;
  final RestaurantInfo? restaurant;
  final List<OrderItemModel> items;

  const OrderModel({
    required this.id,
    required this.orderNumber,
    required this.type,
    required this.typeLabel,
    required this.status,
    required this.statusLabel,
    required this.statusColor,
    required this.subtotal,
    required this.deliveryFee,
    required this.discountAmount,
    required this.taxAmount,
    required this.serviceCharge,
    required this.total,
    this.paymentMethod,
    this.paymentStatus,
    required this.isPaid,
    this.notes,
    this.deliveryAddress,
    required this.personsCount,
    required this.createdAt,
    required this.updatedAt,
    this.customer,
    this.waiter,
    this.courier,
    this.table,
    this.restaurant,
    this.items = const [],
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) => OrderModel(
    id: json['id'],
    orderNumber: json['order_number'],
    type: json['type'],
    typeLabel: json['type_label'] ?? json['type'],
    status: json['status'],
    statusLabel: json['status_label'] ?? json['status'],
    statusColor: json['status_color'] ?? '#FFA500',
    subtotal: (json['subtotal'] ?? 0).toDouble(),
    deliveryFee: (json['delivery_fee'] ?? 0).toDouble(),
    discountAmount: (json['discount_amount'] ?? 0).toDouble(),
    taxAmount: (json['tax_amount'] ?? 0).toDouble(),
    serviceCharge: (json['service_charge'] ?? 0).toDouble(),
    total: (json['total'] ?? 0).toDouble(),
    paymentMethod: json['payment_method'],
    paymentStatus: json['payment_status'],
    isPaid: json['is_paid'] ?? false,
    notes: json['notes'],
    deliveryAddress: json['delivery_address'],
    personsCount: json['persons_count'] ?? 1,
    createdAt: DateTime.parse(json['created_at']),
    updatedAt: DateTime.parse(json['updated_at']),
    customer: json['customer'] != null ? CustomerInfo.fromJson(json['customer']) : null,
    waiter: json['waiter'] != null ? StaffInfo.fromJson(json['waiter']) : null,
    courier: json['courier'] != null ? StaffInfo.fromJson(json['courier']) : null,
    table: json['table'] != null ? TableInfo.fromJson(json['table']) : null,
    restaurant: json['restaurant'] != null ? RestaurantInfo.fromJson(json['restaurant']) : null,
    items: (json['items'] as List<dynamic>? ?? []).map((e) => OrderItemModel.fromJson(e)).toList(),
  );

  bool get isDineIn => type == 'dine_in';
  bool get isDelivery => type == 'delivery';
  bool get isTakeaway => type == 'takeaway';
  bool get isActive => !['completed', 'cancelled'].contains(status);
  bool get canCancel => ['pending', 'confirmed'].contains(status);
}

class OrderItemModel {
  final int id;
  final int? productId;
  final String productName;
  final String? productImage;
  final int quantity;
  final double unitPrice;
  final double modifiersPrice;
  final double totalPrice;
  final String? notes;
  final bool isReady;
  final List<ModifierInfo> modifiers;

  const OrderItemModel({
    required this.id,
    this.productId,
    required this.productName,
    this.productImage,
    required this.quantity,
    required this.unitPrice,
    required this.modifiersPrice,
    required this.totalPrice,
    this.notes,
    required this.isReady,
    this.modifiers = const [],
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) => OrderItemModel(
    id: json['id'],
    productId: json['product_id'],
    productName: json['product_name'],
    productImage: json['product_image'],
    quantity: json['quantity'],
    unitPrice: (json['unit_price'] ?? 0).toDouble(),
    modifiersPrice: (json['modifiers_price'] ?? 0).toDouble(),
    totalPrice: (json['total_price'] ?? 0).toDouble(),
    notes: json['notes'],
    isReady: json['is_ready'] ?? false,
    modifiers: (json['modifiers'] as List<dynamic>? ?? []).map((e) => ModifierInfo.fromJson(e)).toList(),
  );
}

class CustomerInfo {
  final int id;
  final String name;
  final String? phone;
  const CustomerInfo({required this.id, required this.name, this.phone});
  factory CustomerInfo.fromJson(Map<String, dynamic> json) =>
    CustomerInfo(id: json['id'], name: json['name'], phone: json['phone']);
}

class StaffInfo {
  final int id;
  final String name;
  final String? phone;
  const StaffInfo({required this.id, required this.name, this.phone});
  factory StaffInfo.fromJson(Map<String, dynamic> json) =>
    StaffInfo(id: json['id'], name: json['name'], phone: json['phone']);
}

class TableInfo {
  final int id;
  final int number;
  final String? name;
  const TableInfo({required this.id, required this.number, this.name});
  factory TableInfo.fromJson(Map<String, dynamic> json) =>
    TableInfo(id: json['id'], number: json['number'], name: json['name']);
}

class RestaurantInfo {
  final int id;
  final String name;
  final String? logo;
  const RestaurantInfo({required this.id, required this.name, this.logo});
  factory RestaurantInfo.fromJson(Map<String, dynamic> json) =>
    RestaurantInfo(id: json['id'], name: json['name'], logo: json['logo']);
}

class ModifierInfo {
  final int id;
  final String name;
  final double price;
  const ModifierInfo({required this.id, required this.name, required this.price});
  factory ModifierInfo.fromJson(Map<String, dynamic> json) =>
    ModifierInfo(id: json['id'], name: json['name'], price: (json['price'] ?? 0).toDouble());
}
