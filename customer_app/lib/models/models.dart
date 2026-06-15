// =====================
// User
// =====================
class UserModel {
  final int id;
  final String name;
  final String phone;
  final String? email;
  final String? avatar;

  const UserModel({required this.id, required this.name, required this.phone, this.email, this.avatar});

  factory UserModel.fromJson(Map<String, dynamic> j) => UserModel(
    id: j['id'], name: j['name'], phone: j['phone'],
    email: j['email'], avatar: j['avatar'],
  );

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'phone': phone, 'email': email, 'avatar': avatar};
}

// =====================
// Restaurant
// =====================
class RestaurantModel {
  final int id;
  final String name;
  final String? logo, banner, description, address, phone;
  final double? latitude, longitude;
  final double rating, deliveryFee, minOrderAmount;
  final bool isActive, isDeliveryAvailable, isOpenNow;
  final int reviewsCount;

  const RestaurantModel({
    required this.id, required this.name,
    this.logo, this.banner, this.description, this.address, this.phone,
    this.latitude, this.longitude,
    required this.rating, required this.deliveryFee, required this.minOrderAmount,
    required this.isActive, required this.isDeliveryAvailable, required this.isOpenNow,
    required this.reviewsCount,
  });

  factory RestaurantModel.fromJson(Map<String, dynamic> j) => RestaurantModel(
    id: j['id'], name: j['name'], logo: j['logo'], banner: j['banner'],
    description: j['description'], address: j['address'], phone: j['phone'],
    latitude: j['latitude']?.toDouble(), longitude: j['longitude']?.toDouble(),
    rating: (j['rating'] ?? 0).toDouble(),
    deliveryFee: (j['delivery_fee'] ?? 0).toDouble(),
    minOrderAmount: (j['min_order_amount'] ?? 0).toDouble(),
    isActive: j['is_active'] ?? true,
    isDeliveryAvailable: j['is_delivery_available'] ?? false,
    isOpenNow: j['is_open_now'] ?? true,
    reviewsCount: j['reviews_count'] ?? 0,
  );
}

// =====================
// Category
// =====================
class CategoryModel {
  final int id;
  final String nameUz;
  final String? nameRu, image;
  final List<ProductModel> products;
  final List<CategoryModel> children;

  const CategoryModel({
    required this.id, required this.nameUz,
    this.nameRu, this.image,
    this.products = const [], this.children = const [],
  });

  String get name => nameUz;

  factory CategoryModel.fromJson(Map<String, dynamic> j) => CategoryModel(
    id: j['id'], nameUz: j['name_uz'] ?? j['name'] ?? '',
    nameRu: j['name_ru'], image: j['image'],
    products: (j['products'] as List? ?? []).map((e) => ProductModel.fromJson(e)).toList(),
    children: (j['children'] as List? ?? []).map((e) => CategoryModel.fromJson(e)).toList(),
  );
}

// =====================
// Product
// =====================
class ProductModel {
  final int id;
  final String nameUz;
  final String? nameRu, descriptionUz, descriptionRu, image;
  final double price;
  final double? oldPrice;
  final int cookingTimeMin;
  final int? calories;
  final double? weight;
  final String weightUnit;
  final bool isAvailable, isPopular;
  final List<ModifierGroupModel> modifierGroups;
  final int? categoryId;

  const ProductModel({
    required this.id, required this.nameUz,
    this.nameRu, this.descriptionUz, this.descriptionRu, this.image,
    required this.price, this.oldPrice,
    required this.cookingTimeMin,
    this.calories, this.weight, required this.weightUnit,
    required this.isAvailable, required this.isPopular,
    this.modifierGroups = const [],
    this.categoryId,
  });

  String get name => nameUz;
  String get description => descriptionUz ?? '';
  bool get hasDiscount => oldPrice != null && oldPrice! > price;
  double get discountPercent => hasDiscount ? ((oldPrice! - price) / oldPrice! * 100).roundToDouble() : 0;
  String get formattedPrice => '${_fmt(price)} so\'m';
  String get formattedWeight => weight != null ? '${weight!.toStringAsFixed(0)} $weightUnit' : '';

  String _fmt(double v) => v >= 1000
      ? v.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]} ')
      : v.toStringAsFixed(0);

  factory ProductModel.fromJson(Map<String, dynamic> j) => ProductModel(
    id: j['id'], nameUz: j['name_uz'] ?? j['name'] ?? '',
    nameRu: j['name_ru'],
    descriptionUz: j['description_uz'] ?? j['description'],
    descriptionRu: j['description_ru'],
    image: j['image'],
    price: (j['price'] ?? 0).toDouble(),
    oldPrice: j['old_price'] != null ? (j['old_price']).toDouble() : null,
    cookingTimeMin: j['cooking_time_min'] ?? 15,
    calories: j['calories'],
    weight: j['weight']?.toDouble(),
    weightUnit: j['weight_unit'] ?? 'g',
    isAvailable: j['is_available'] ?? true,
    isPopular: j['is_popular'] ?? false,
    modifierGroups: (j['modifier_groups'] as List? ?? []).map((e) => ModifierGroupModel.fromJson(e)).toList(),
    categoryId: j['category']?['id'],
  );
}

// =====================
// Modifiers
// =====================
class ModifierGroupModel {
  final int id;
  final String name;
  final bool isRequired, isMultiple;
  final int minSelect, maxSelect;
  final List<ModifierModel> modifiers;

  const ModifierGroupModel({
    required this.id, required this.name,
    required this.isRequired, required this.isMultiple,
    required this.minSelect, required this.maxSelect,
    this.modifiers = const [],
  });

  factory ModifierGroupModel.fromJson(Map<String, dynamic> j) => ModifierGroupModel(
    id: j['id'], name: j['name'] ?? j['name_uz'] ?? '',
    isRequired: j['is_required'] ?? false,
    isMultiple: j['is_multiple'] ?? false,
    minSelect: j['min_select'] ?? 0,
    maxSelect: j['max_select'] ?? 1,
    modifiers: (j['modifiers'] as List? ?? []).map((e) => ModifierModel.fromJson(e)).toList(),
  );
}

class ModifierModel {
  final int id;
  final String name;
  final double price;
  final bool isAvailable;

  const ModifierModel({required this.id, required this.name, required this.price, required this.isAvailable});

  factory ModifierModel.fromJson(Map<String, dynamic> j) => ModifierModel(
    id: j['id'], name: j['name'] ?? j['name_uz'] ?? '',
    price: (j['price'] ?? 0).toDouble(),
    isAvailable: j['is_available'] ?? true,
  );
}

// =====================
// Cart
// =====================
class CartItem {
  final ProductModel product;
  final int quantity;
  final List<ModifierModel> selectedModifiers;
  final String? notes;

  const CartItem({
    required this.product,
    required this.quantity,
    this.selectedModifiers = const [],
    this.notes,
  });

  double get modifiersTotal => selectedModifiers.fold(0, (sum, m) => sum + m.price);
  double get unitTotal => product.price + modifiersTotal;
  double get total => unitTotal * quantity;

  CartItem copyWith({int? quantity, List<ModifierModel>? modifiers, String? notes}) => CartItem(
    product: product,
    quantity: quantity ?? this.quantity,
    selectedModifiers: modifiers ?? selectedModifiers,
    notes: notes ?? this.notes,
  );
}

// =====================
// Order
// =====================
class OrderModel {
  final int id;
  final String orderNumber, type, typeLabel, status, statusLabel, statusColor;
  final double subtotal, deliveryFee, total;
  final String? paymentMethod, notes, deliveryAddress;
  final bool isPaid;
  final DateTime createdAt;
  final RestaurantModel? restaurant;
  final List<OrderItemModel> items;
  final List<OrderStatusLog> statusLogs;
  final CourierInfo? courier;

  const OrderModel({
    required this.id, required this.orderNumber,
    required this.type, required this.typeLabel,
    required this.status, required this.statusLabel, required this.statusColor,
    required this.subtotal, required this.deliveryFee, required this.total,
    this.paymentMethod, this.notes, this.deliveryAddress,
    required this.isPaid, required this.createdAt,
    this.restaurant, this.items = const [],
    this.statusLogs = const [], this.courier,
  });

  factory OrderModel.fromJson(Map<String, dynamic> j) => OrderModel(
    id: j['id'], orderNumber: j['order_number'],
    type: j['type'], typeLabel: j['type_label'] ?? j['type'],
    status: j['status'], statusLabel: j['status_label'] ?? j['status'],
    statusColor: j['status_color'] ?? '#F39C12',
    subtotal: (j['subtotal'] ?? 0).toDouble(),
    deliveryFee: (j['delivery_fee'] ?? 0).toDouble(),
    total: (j['total'] ?? 0).toDouble(),
    paymentMethod: j['payment_method'],
    notes: j['notes'],
    deliveryAddress: j['delivery_address'],
    isPaid: j['is_paid'] ?? false,
    createdAt: DateTime.parse(j['created_at']),
    restaurant: j['restaurant'] != null ? RestaurantModel.fromJson(j['restaurant']) : null,
    items: (j['items'] as List? ?? []).map((e) => OrderItemModel.fromJson(e)).toList(),
    statusLogs: (j['status_logs'] as List? ?? []).map((e) => OrderStatusLog.fromJson(e)).toList(),
    courier: j['courier'] != null ? CourierInfo.fromJson(j['courier']) : null,
  );

  bool get isActive => !['completed', 'cancelled'].contains(status);
  bool get canCancel => ['pending', 'confirmed'].contains(status);
  bool get isDelivery => type == 'delivery';
}

class OrderItemModel {
  final int id;
  final String productName;
  final String? productImage;
  final int quantity;
  final double unitPrice, totalPrice;
  final bool isReady;

  const OrderItemModel({
    required this.id, required this.productName, this.productImage,
    required this.quantity, required this.unitPrice, required this.totalPrice,
    required this.isReady,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> j) => OrderItemModel(
    id: j['id'], productName: j['product_name'], productImage: j['product_image'],
    quantity: j['quantity'],
    unitPrice: (j['unit_price'] ?? 0).toDouble(),
    totalPrice: (j['total_price'] ?? 0).toDouble(),
    isReady: j['is_ready'] ?? false,
  );
}

class OrderStatusLog {
  final String? from;
  final String to, toLabel;
  final String? changedBy;
  final DateTime createdAt;

  const OrderStatusLog({this.from, required this.to, required this.toLabel, this.changedBy, required this.createdAt});

  factory OrderStatusLog.fromJson(Map<String, dynamic> j) => OrderStatusLog(
    from: j['from'], to: j['to'], toLabel: j['to_label'] ?? j['to'],
    changedBy: j['changed_by'],
    createdAt: DateTime.parse(j['created_at']),
  );
}

class CourierInfo {
  final int id;
  final String name;
  final String? phone, avatar;

  const CourierInfo({required this.id, required this.name, this.phone, this.avatar});

  factory CourierInfo.fromJson(Map<String, dynamic> j) =>
    CourierInfo(id: j['id'], name: j['name'], phone: j['phone'], avatar: j['avatar']);
}
