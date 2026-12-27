import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_provider.dart';
import '../data/orders_repository.dart';
import '../domain/order_model.dart';

final ordersRepositoryProvider = Provider<OrdersRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return OrdersRepository(apiClient);
});

class OrdersNotifier extends StateNotifier<AsyncValue<List<OrderModel>>> {
  final OrdersRepository _repository;

  OrdersNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadCustomerOrders();
  }

  Future<void> loadCustomerOrders() async {
    state = const AsyncValue.loading();
    try {
      final orders = await _repository.getCustomerOrders();
      state = AsyncValue.data(orders);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> loadMerchantOrders() async {
    state = const AsyncValue.loading();
    try {
      final orders = await _repository.getMerchantOrders();
      state = AsyncValue.data(orders);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<bool> placeOrder(OrderModel order) async {
    try {
      await _repository.placeOrder(order);
      await loadCustomerOrders();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> updateStatus(String orderId, OrderStatus status) async {
    try {
      final success = await _repository.updateOrderStatus(orderId, status);
      if (success) {
        final current = state.value ?? [];
        state = AsyncValue.data(
          current.map((o) => o.id == orderId ? o.copyWith(status: status) : o).toList(),
        );
      }
      return success;
    } catch (_) {
      return false;
    }
  }
}

final ordersProvider =
    StateNotifierProvider<OrdersNotifier, AsyncValue<List<OrderModel>>>((ref) {
  final repo = ref.watch(ordersRepositoryProvider);
  return OrdersNotifier(repo);
});
