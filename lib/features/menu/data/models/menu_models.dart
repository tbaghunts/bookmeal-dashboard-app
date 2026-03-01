// ─── Category ─────────────────────────────────────────────────────────────────

class Category {
  final String id;
  final String businessId;
  final String name;
  final int sortOrder;
  final String color;
  final String? description;
  final String? parentId;
  final bool? isAvailable;
  final bool? isFeatured;
  final String? image;

  const Category({
    required this.id,
    required this.businessId,
    required this.name,
    required this.sortOrder,
    required this.color,
    this.description,
    this.parentId,
    this.isAvailable,
    this.isFeatured,
    this.image,
  });

  factory Category.fromJson(Map<String, dynamic> json) => Category(
        id: json['id'].toString(),
        businessId: json['business_id'].toString(),
        name: json['name'] as String,
        sortOrder: json['sort_order'] as int? ?? 0,
        color: json['color'] as String? ?? '#6B7280',
        description: json['description'] as String?,
        parentId: json['parent_id']?.toString(),
        isAvailable: json['is_available'] as bool?,
        isFeatured: json['is_featured'] as bool?,
        image: json['image'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'business_id': businessId,
        'name': name,
        'sort_order': sortOrder,
        'color': color,
        if (description != null) 'description': description,
        if (parentId != null) 'parent_id': parentId,
        if (isAvailable != null) 'is_available': isAvailable,
        if (isFeatured != null) 'is_featured': isFeatured,
        if (image != null) 'image': image,
      };
}

// ─── Ingredient ───────────────────────────────────────────────────────────────

class Ingredient {
  final String id;
  final String businessId;
  final String name;
  final String unit;
  final String? description;
  final String? category;
  final double? costPerUnit;
  final List<String>? allergens;
  final List<String>? dietTypes;
  final bool? isActive;

  const Ingredient({
    required this.id,
    required this.businessId,
    required this.name,
    required this.unit,
    this.description,
    this.category,
    this.costPerUnit,
    this.allergens,
    this.dietTypes,
    this.isActive,
  });

  factory Ingredient.fromJson(Map<String, dynamic> json) => Ingredient(
        id: json['id'].toString(),
        businessId: json['business_id'].toString(),
        name: json['name'] as String,
        unit: json['unit'] as String? ?? 'g',
        description: json['description'] as String?,
        category: json['category'] as String?,
        costPerUnit: (json['cost_per_unit'] as num?)?.toDouble(),
        allergens: (json['allergens'] as List?)?.cast<String>(),
        dietTypes: (json['diet_types'] as List?)?.cast<String>(),
        isActive: json['is_active'] as bool?,
      );

  Map<String, dynamic> toJson() => {
        'business_id': businessId,
        'name': name,
        'unit': unit,
        if (description != null) 'description': description,
        if (category != null) 'category': category,
        if (costPerUnit != null) 'cost_per_unit': costPerUnit,
        if (allergens != null) 'allergens': allergens,
        if (dietTypes != null) 'diet_types': dietTypes,
        if (isActive != null) 'is_active': isActive,
      };
}

// ─── Dish ─────────────────────────────────────────────────────────────────────

class DishIngredient {
  final String ingredientId;
  final double quantity;

  const DishIngredient({required this.ingredientId, required this.quantity});

  factory DishIngredient.fromJson(Map<String, dynamic> json) =>
      DishIngredient(
        ingredientId: json['ingredient_id'].toString(),
        quantity: (json['quantity'] as num).toDouble(),
      );

  Map<String, dynamic> toJson() => {
        'ingredient_id': ingredientId,
        'quantity': quantity,
      };
}

class Dish {
  final String id;
  final String businessId;
  final String categoryId;
  final String name;
  final String description;
  final double price;
  final bool isAvailable;
  final int preparationTime;
  final List<DishIngredient> ingredients;
  final String? sku;
  final double? costPrice;
  final int? calories;
  final List<String>? allergens;
  final List<String>? dietTypes;
  final List<String>? images;
  final bool? isFeatured;
  final bool? isPopular;
  final bool? isNew;
  final int? spicyLevel;
  final double? discountValue;
  final String? discountType;

  const Dish({
    required this.id,
    required this.businessId,
    required this.categoryId,
    required this.name,
    required this.description,
    required this.price,
    required this.isAvailable,
    required this.preparationTime,
    required this.ingredients,
    this.sku,
    this.costPrice,
    this.calories,
    this.allergens,
    this.dietTypes,
    this.images,
    this.isFeatured,
    this.isPopular,
    this.isNew,
    this.spicyLevel,
    this.discountValue,
    this.discountType,
  });

  factory Dish.fromJson(Map<String, dynamic> json) => Dish(
        id: json['id'].toString(),
        businessId: json['business_id'].toString(),
        categoryId: json['category_id'].toString(),
        name: json['name'] as String,
        description: json['description'] as String? ?? '',
        price: (json['price'] as num).toDouble(),
        isAvailable: json['is_available'] as bool? ?? true,
        preparationTime: json['preparation_time'] as int? ?? 0,
        ingredients: (json['ingredients'] as List? ?? [])
            .map((e) => DishIngredient.fromJson(e as Map<String, dynamic>))
            .toList(),
        sku: json['sku'] as String?,
        costPrice: (json['cost_price'] as num?)?.toDouble(),
        calories: json['calories'] as int?,
        allergens: (json['allergens'] as List?)?.cast<String>(),
        dietTypes: (json['diet_types'] as List?)?.cast<String>(),
        images: (json['images'] as List?)?.cast<String>(),
        isFeatured: json['is_featured'] as bool?,
        isPopular: json['is_popular'] as bool?,
        isNew: json['is_new'] as bool?,
        spicyLevel: json['spicy_level'] as int?,
        discountValue: (json['discount_value'] as num?)?.toDouble(),
        discountType: json['discount_type'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'business_id': businessId,
        'category_id': categoryId,
        'name': name,
        'description': description,
        'price': price,
        'is_available': isAvailable,
        'preparation_time': preparationTime,
        'ingredients': ingredients.map((e) => e.toJson()).toList(),
        if (sku != null) 'sku': sku,
        if (costPrice != null) 'cost_price': costPrice,
        if (calories != null) 'calories': calories,
        if (allergens != null) 'allergens': allergens,
        if (dietTypes != null) 'diet_types': dietTypes,
        if (images != null) 'images': images,
        if (isFeatured != null) 'is_featured': isFeatured,
        if (isPopular != null) 'is_popular': isPopular,
        if (isNew != null) 'is_new': isNew,
        if (spicyLevel != null) 'spicy_level': spicyLevel,
        if (discountValue != null) 'discount_value': discountValue,
        if (discountType != null) 'discount_type': discountType,
      };

  /// Effective price after discount.
  double get effectivePrice {
    if (discountValue == null || discountValue == 0) return price;
    if (discountType == 'percentage') {
      return price * (1 - discountValue! / 100);
    }
    return price - discountValue!;
  }
}
