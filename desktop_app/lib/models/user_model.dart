class UserModel {
  final int id;
  final String name;
  final String phone;
  final String? email;
  final String role;
  final String roleLabel;
  final String? avatar;
  final bool isActive;
  final int? restaurantId;

  const UserModel({
    required this.id,
    required this.name,
    required this.phone,
    this.email,
    required this.role,
    required this.roleLabel,
    this.avatar,
    required this.isActive,
    this.restaurantId,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
    id: json['id'],
    name: json['name'],
    phone: json['phone'],
    email: json['email'],
    role: json['role'],
    roleLabel: json['role_label'] ?? json['role'],
    avatar: json['avatar'],
    isActive: json['is_active'] ?? true,
    restaurantId: json['restaurant_id'],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'phone': phone,
    'email': email,
    'role': role,
    'role_label': roleLabel,
    'avatar': avatar,
    'is_active': isActive,
    'restaurant_id': restaurantId,
  };

  bool get isAdmin => role == 'admin' || role == 'super_admin';
  bool get isWaiter => role == 'waiter';
  bool get isChef => role == 'chef';
  bool get isCourier => role == 'courier';
}

class RestaurantModel {
  final int id;
  final String name;
  final String? logo;
  final String? phone;
  final String? address;
  final bool isActive;
  final double rating;
  final double deliveryFee;
  final bool isDeliveryAvailable;

  const RestaurantModel({
    required this.id,
    required this.name,
    this.logo,
    this.phone,
    this.address,
    required this.isActive,
    required this.rating,
    required this.deliveryFee,
    required this.isDeliveryAvailable,
  });

  factory RestaurantModel.fromJson(Map<String, dynamic> json) => RestaurantModel(
    id: json['id'],
    name: json['name'],
    logo: json['logo'],
    phone: json['phone'],
    address: json['address'],
    isActive: json['is_active'] ?? true,
    rating: (json['rating'] ?? 0).toDouble(),
    deliveryFee: (json['delivery_fee'] ?? 0).toDouble(),
    isDeliveryAvailable: json['is_delivery_available'] ?? false,
  );
}
