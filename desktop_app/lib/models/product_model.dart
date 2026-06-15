class ProductModel {
  final int id;
  final String name;
  final String nameUz;
  final String? nameRu;
  final String? description;
  final double price;
  final double? oldPrice;
  final double discountPercent;
  final String? image;
  final List<String> images;
  final int cookingTimeMin;
  final int? calories;
  final double? weight;
  final String weightUnit;
  final bool isActive;
  final bool isAvailable;
  final bool isPopular;
  final int sortOrder;
  final CategoryInfo? category;
  final List<ModifierGroupModel> modifierGroups;

  const ProductModel({
    required this.id,
    required this.name,
    required this.nameUz,
    this.nameRu,
    this.description,
    required this.price,
    this.oldPrice,
    required this.discountPercent,
    this.image,
    this.images = const [],
    required this.cookingTimeMin,
    this.calories,
    this.weight,
    required this.weightUnit,
    required this.isActive,
    required this.isAvailable,
    required this.isPopular,
    required this.sortOrder,
    this.category,
    this.modifierGroups = const [],
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) => ProductModel(
    id: json['id'],
    name: json['name'] ?? json['name_uz'] ?? '',
    nameUz: json['name_uz'] ?? '',
    nameRu: json['name_ru'],
    description: json['description'] ?? json['description_uz'],
    price: (json['price'] ?? 0).toDouble(),
    oldPrice: json['old_price'] != null ? (json['old_price']).toDouble() : null,
    discountPercent: (json['discount_percent'] ?? 0).toDouble(),
    image: json['image'],
    images: List<String>.from(json['images'] ?? []),
    cookingTimeMin: json['cooking_time_min'] ?? 15,
    calories: json['calories'],
    weight: json['weight'] != null ? (json['weight']).toDouble() : null,
    weightUnit: json['weight_unit'] ?? 'g',
    isActive: json['is_active'] ?? true,
    isAvailable: json['is_available'] ?? true,
    isPopular: json['is_popular'] ?? false,
    sortOrder: json['sort_order'] ?? 0,
    category: json['category'] != null ? CategoryInfo.fromJson(json['category']) : null,
    modifierGroups: (json['modifier_groups'] as List<dynamic>? ?? [])
        .map((e) => ModifierGroupModel.fromJson(e)).toList(),
  );

  String get formattedPrice => '${price.toStringAsFixed(0)} so\'m';
  String get formattedWeight => weight != null ? '${weight!.toStringAsFixed(0)} $weightUnit' : '';
}

class CategoryModel {
  final int id;
  final String name;
  final String nameUz;
  final String? nameRu;
  final String? image;
  final int sortOrder;
  final bool isActive;
  final int? parentId;
  final List<ProductModel> products;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.nameUz,
    this.nameRu,
    this.image,
    required this.sortOrder,
    required this.isActive,
    this.parentId,
    this.products = const [],
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) => CategoryModel(
    id: json['id'],
    name: json['name'] ?? json['name_uz'] ?? '',
    nameUz: json['name_uz'] ?? '',
    nameRu: json['name_ru'],
    image: json['image'],
    sortOrder: json['sort_order'] ?? 0,
    isActive: json['is_active'] ?? true,
    parentId: json['parent_id'],
    products: (json['products'] as List<dynamic>? ?? [])
        .map((e) => ProductModel.fromJson(e)).toList(),
  );
}

class CategoryInfo {
  final int id;
  final String name;
  const CategoryInfo({required this.id, required this.name});
  factory CategoryInfo.fromJson(Map<String, dynamic> json) =>
    CategoryInfo(id: json['id'], name: json['name'] ?? json['name_uz'] ?? '');
}

class ModifierGroupModel {
  final int id;
  final String name;
  final bool isRequired;
  final bool isMultiple;
  final int minSelect;
  final int maxSelect;
  final List<ModifierModel> modifiers;

  const ModifierGroupModel({
    required this.id,
    required this.name,
    required this.isRequired,
    required this.isMultiple,
    required this.minSelect,
    required this.maxSelect,
    this.modifiers = const [],
  });

  factory ModifierGroupModel.fromJson(Map<String, dynamic> json) => ModifierGroupModel(
    id: json['id'],
    name: json['name'] ?? json['name_uz'] ?? '',
    isRequired: json['is_required'] ?? false,
    isMultiple: json['is_multiple'] ?? false,
    minSelect: json['min_select'] ?? 0,
    maxSelect: json['max_select'] ?? 1,
    modifiers: (json['modifiers'] as List<dynamic>? ?? [])
        .map((e) => ModifierModel.fromJson(e)).toList(),
  );
}

class ModifierModel {
  final int id;
  final String name;
  final double price;
  final bool isAvailable;

  const ModifierModel({
    required this.id,
    required this.name,
    required this.price,
    required this.isAvailable,
  });

  factory ModifierModel.fromJson(Map<String, dynamic> json) => ModifierModel(
    id: json['id'],
    name: json['name'] ?? json['name_uz'] ?? '',
    price: (json['price'] ?? 0).toDouble(),
    isAvailable: json['is_available'] ?? true,
  );
}
