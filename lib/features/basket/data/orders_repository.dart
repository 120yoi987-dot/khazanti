import '../../../core/network/api_client.dart';
import '../../market/data/mock_products.dart';
import '../domain/order_model.dart';

class OrdersRepository {
  final ApiClient _apiClient;
  final List<OrderModel> _mockOrders = [
    OrderModel(
      id: 'ORD-1042',
      customerName: 'أحمد محمود',
      city: 'رام الله والبيرة',
      items: [
        OrderItem(
          product: mockProducts[0],
          color: 'طوبي',
          size: 'M',
          quantity: 1,
          unitPrice: 85.0,
        ),
        OrderItem(
          product: mockProducts[1],
          color: 'كحلي',
          size: 'L',
          quantity: 1,
          unitPrice: 110.0,
        ),
      ],
      deliveryFee: 15.0,
      totalAmount: 210.0,
      status: OrderStatus.preparing,
      paymentMethod: 'الدفع عند الاستلام',
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    OrderModel(
      id: 'ORD-1039',
      customerName: 'سارة خالد',
      city: 'نابلس',
      items: [
        OrderItem(
          product: mockProducts[2],
          color: 'رملي',
          size: 'S',
          quantity: 2,
          unitPrice: 95.0,
        ),
      ],
      deliveryFee: 0.0,
      totalAmount: 190.0,
      status: OrderStatus.delivered,
      paymentMethod: 'فيزا / بطاقة بنكية',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
  ];

  OrdersRepository(this._apiClient);

  Future<List<OrderModel>> getCustomerOrders() async {
    await _apiClient.get('/orders/customer');
    return List.unmodifiable(_mockOrders);
  }

  Future<List<OrderModel>> getMerchantOrders() async {
    await _apiClient.get('/orders/merchant');
    return List.unmodifiable(_mockOrders);
  }

  Future<OrderModel> placeOrder(OrderModel newOrder) async {
    await _apiClient.post('/orders', {
      'id': newOrder.id,
      'totalAmount': newOrder.totalAmount,
      'paymentMethod': newOrder.paymentMethod,
    });
    _mockOrders.insert(0, newOrder);
    return newOrder;
  }

  Future<bool> updateOrderStatus(String orderId, OrderStatus newStatus) async {
    await _apiClient.put('/orders/$orderId/status', {'status': newStatus.name});
    final index = _mockOrders.indexWhere((o) => o.id == orderId);
    if (index != -1) {
      _mockOrders[index] = _mockOrders[index].copyWith(status: newStatus);
      return true;
    }
    return false;
  }
}
