class StockItem {
  final String id;
  final String businessId;
  final String ingredientId;
  final double quantity;
  final String unit;
  final double threshold;
  final String lastUpdated;
  // Joined ingredient info (returned by API)
  final String? ingredientName;

  const StockItem({
    required this.id,
    required this.businessId,
    required this.ingredientId,
    required this.quantity,
    required this.unit,
    required this.threshold,
    required this.lastUpdated,
    this.ingredientName,
  });

  factory StockItem.fromJson(Map<String, dynamic> json) => StockItem(
        id: json['id'].toString(),
        businessId: json['business_id'].toString(),
        ingredientId: json['ingredient_id'].toString(),
        quantity: (json['quantity'] as num).toDouble(),
        unit: json['unit'] as String? ?? 'g',
        threshold: (json['threshold'] as num?)?.toDouble() ?? 0,
        lastUpdated: json['last_updated'] as String? ?? '',
        ingredientName: json['ingredient_name'] as String? ??
            (json['ingredient'] as Map<String, dynamic>?)?['name'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'business_id': businessId,
        'ingredient_id': ingredientId,
        'quantity': quantity,
        'unit': unit,
        'threshold': threshold,
      };

  bool get isLow => quantity <= threshold;
}
