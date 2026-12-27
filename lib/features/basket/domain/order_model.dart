import '../../market/domain/product.dart';

enum OrderStatus { pending, preparing, ready, delivered, cancelled }

class OrderItem {
  final Product product;
  final String color;
  final String size;
  final int quantity;
  final double unitPrice;

  const OrderItem({
    required this.product,
    required this.color,
    required this.size,
    required this.quantity,
    required this.unitPrice,
  });

  double get totalPrice => unitPrice * quantity;
}

class OrderModel {
  final String id;
  final String customerName;
  final String city;
  final List<OrderItem> items;
  final double deliveryFee;
  final double totalAmount;
  final OrderStatus status;
  final String paymentMethod;
  final DateTime createdAt;

  const OrderModel({
    required this.id,
    required this.customerName,
    required this.city,
    required this.items,
    required this.deliveryFee,
    required this.totalAmount,
    required this.status,
    required this.paymentMethod,
    required this.createdAt,
  });

  OrderModel copyWith({
    String? id,
    String? customerName,
    String? city,
    List<OrderItem>? items,
    double? deliveryFee,
    double? totalAmount,
    OrderStatus? status,
    String? paymentMethod,
    DateTime? createdAt,
  }) {
    return OrderModel(
      id: id ?? this.id,
      customerName: customerName ?? this.customerName,
      city: city ?? this.city,
      items: items ?? this.items,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      totalAmount: totalAmount ?? this.totalAmount,
      status: status ?? this.status,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
