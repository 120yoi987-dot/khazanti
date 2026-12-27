import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../basket/domain/order_model.dart';
import '../../basket/providers/orders_provider.dart';

class MerchantOrdersScreen extends ConsumerWidget {
  const MerchantOrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersState = ref.watch(ordersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('إدارة الطلبات الواردة'),
      ),
      body: ordersState.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.ink)),
        error: (err, _) => Center(child: Text('حدث خطأ: $err')),
        data: (orders) {
          if (orders.isEmpty) {
            return const Center(child: Text('لا توجد طلبات جديدة حتى الآن'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(18),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];

              return Card(
                color: AppColors.stone,
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'طلب ${order.id}',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.ink),
                          ),
                          Chip(
                            backgroundColor: order.status == OrderStatus.pending
                                ? AppColors.gold
                                : Colors.blue.shade100,
                            label: Text(
                              _statusLabel(order.status),
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text('الزبون: ${order.customerName}'),
                      Text('العنوان والمدينة: ${order.city}'),
                      const SizedBox(height: 8),
                      for (final item in order.items)
                        Text(
                          '• ${item.product.name} (${item.color} • ${item.size}) × ${item.quantity}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      const SizedBox(height: 8),
                      Text(
                        'المبلغ الإجمالي: ${order.totalAmount.toInt()} ₪ (${order.paymentMethod})',
                        style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          if (order.status == OrderStatus.pending) ...[
                            Expanded(
                              child: FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.ink,
                                  foregroundColor: AppColors.gold,
                                ),
                                onPressed: () {
                                  ref
                                      .read(ordersProvider.notifier)
                                      .updateStatus(order.id, OrderStatus.preparing);
                                },
                                child: const Text('قبول وتجهيز'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            OutlinedButton(
                              onPressed: () {
                                ref
                                    .read(ordersProvider.notifier)
                                    .updateStatus(order.id, OrderStatus.cancelled);
                              },
                              child: const Text('رفض'),
                            ),
                          ] else if (order.status == OrderStatus.preparing) ...[
                            Expanded(
                              child: FilledButton.icon(
                                style: FilledButton.styleFrom(
                                  backgroundColor: Colors.blue.shade700,
                                  foregroundColor: Colors.white,
                                ),
                                onPressed: () {
                                  ref
                                      .read(ordersProvider.notifier)
                                      .updateStatus(order.id, OrderStatus.ready);
                                },
                                icon: const Icon(Icons.local_shipping),
                                label: const Text('تسليم للمندوب'),
                              ),
                            ),
                          ],
                          const SizedBox(width: 8),
                          IconButton.filledTonal(
                            tooltip: 'طباعة بوليصة التوصيل QR Code',
                            onPressed: () => _showShippingLabelDialog(context, order),
                            icon: const Icon(Icons.qr_code_2),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showShippingLabelDialog(BuildContext context, OrderModel order) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.cream,
        title: Row(
          children: [
            const Icon(Icons.print, color: AppColors.ink),
            const SizedBox(width: 8),
            Text('بوليصة توصيل ${order.id}'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.stone,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  const Icon(Icons.qr_code, size: 80, color: AppColors.ink),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('المرسل: متجر نَسج', style: const TextStyle(fontWeight: FontWeight.bold)),
                      Text('المستلم: ${order.customerName}'),
                      Text('المدينة: ${order.city}'),
                      Text('المبلغ المطلوب: ${order.totalAmount.toInt()} ₪'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'جاهز للطباعة على الطابعة الحرارية للمندوب (Thermal Printer).',
              style: TextStyle(fontSize: 12, color: Colors.black54),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إغلاق'),
          ),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: AppColors.ink, foregroundColor: AppColors.gold),
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('جاري إرسال البوليصة للطابعة الحرارية...')),
              );
            },
            icon: const Icon(Icons.print),
            label: const Text('طباعة البوليصة'),
          ),
        ],
      ),
    );
  }

  String _statusLabel(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return 'طلب جديد';
      case OrderStatus.preparing:
        return 'قيد التجهيز';
      case OrderStatus.ready:
        return 'تم تسليمه للمندوب';
      case OrderStatus.delivered:
        return 'مكتمل';
      case OrderStatus.cancelled:
        return 'ملغي';
    }
  }
}
