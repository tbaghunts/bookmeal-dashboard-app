class OrderItem {
  final String dishId;
  final String dishName;
  final int quantity;
  final double unitPrice;
  final String? note;

  const OrderItem({
    required this.dishId,
    required this.dishName,
    required this.quantity,
    required this.unitPrice,
    this.note,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
        dishId: json['dish_id'].toString(),
        dishName: json['dish_name'] as String,
        quantity: json['quantity'] as int,
        unitPrice: (json['unit_price'] as num).toDouble(),
        note: json['note'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'dish_id': dishId,
        'dish_name': dishName,
        'quantity': quantity,
        'unit_price': unitPrice,
        if (note != null) 'note': note,
      };
}

enum OrderStatus {
  pending,
  preparing,
  ready,
  delivering,
  delivered,
  paid,
  cancelled;

  static OrderStatus fromString(String s) =>
      OrderStatus.values.firstWhere((e) => e.name == s,
          orElse: () => OrderStatus.pending);

  String get label => switch (this) {
        OrderStatus.pending => 'Pending',
        OrderStatus.preparing => 'Preparing',
        OrderStatus.ready => 'Ready',
        OrderStatus.delivering => 'Delivering',
        OrderStatus.delivered => 'Delivered',
        OrderStatus.paid => 'Paid',
        OrderStatus.cancelled => 'Cancelled',
      };
}

class Order {
  final String id;
  final String businessId;
  final String tableId;
  final int tableNumber;
  final List<OrderItem> items;
  final OrderStatus status;
  final double total;
  final String placedAt;
  final String? orderType; // 'dine-in' | 'reservation' | 'delivery'
  final String? customerName;
  final String? customerPhone;
  final String? deliveryAddress;

  const Order({
    required this.id,
    required this.businessId,
    required this.tableId,
    required this.tableNumber,
    required this.items,
    required this.status,
    required this.total,
    required this.placedAt,
    this.orderType,
    this.customerName,
    this.customerPhone,
    this.deliveryAddress,
  });

  factory Order.fromJson(Map<String, dynamic> json) => Order(
        id: json['id'].toString(),
        businessId: json['business_id'].toString(),
        tableId: json['table_id'].toString(),
        tableNumber: json['table_number'] as int? ?? 0,
        items: (json['items'] as List? ?? [])
            .map((e) => OrderItem.fromJson(e as Map<String, dynamic>))
            .toList(),
        status: OrderStatus.fromString(json['status'] as String? ?? 'pending'),
        total: (json['total'] as num?)?.toDouble() ?? 0,
        placedAt: json['placed_at'] as String? ?? '',
        orderType: json['order_type'] as String?,
        customerName: json['customer_name'] as String?,
        customerPhone: json['customer_phone'] as String?,
        deliveryAddress: json['delivery_address'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'business_id': businessId,
        'table_id': tableId,
        'items': items.map((e) => e.toJson()).toList(),
        if (orderType != null) 'order_type': orderType,
        if (customerName != null) 'customer_name': customerName,
        if (customerPhone != null) 'customer_phone': customerPhone,
        if (deliveryAddress != null) 'delivery_address': deliveryAddress,
      };
}
