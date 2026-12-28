import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../basket/domain/order_model.dart';
import '../../basket/providers/orders_provider.dart';
import 'order_invoice_dialog.dart';

class OrdersHistoryScreen extends ConsumerWidget {
  const OrdersHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersState = ref.watch(ordersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('سجل طلبياتي'),
      ),
      body: ordersState.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.ink)),
        error: (err, _) => Center(child: Text('حدث خطأ في تحميل الطلبات: $err')),
        data: (orders) {
          if (orders.isEmpty) {
            return const Center(
              child: Text('لا توجد طلبات سابقة حتى الآن', style: TextStyle(fontSize: 16)),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(18),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              final step = _getStepFromStatus(order.status);
              final statusText = _getStatusText(order.status);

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
                            order.id,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AppColors.ink),
                          ),
                          Text(
                            '${order.createdAt.day}/${order.createdAt.month}/${order.createdAt.year}',
                            style: const TextStyle(color: Colors.black54, fontSize: 12),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text('المدينة: ${order.city}'),
                      Text('عدد القطع: ${order.items.length} قطعة'),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('المبلغ الإجمالي: ${order.totalAmount.toInt()} ₪',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.ink)),
                          Row(
                            children: [
                              IconButton(
                                tooltip: 'عرض وتصدير الفاتورة',
                                icon: const Icon(Icons.receipt_long, color: AppColors.ink),
                                onPressed: () => showOrderInvoiceDialog(context, order),
                              ),
                              Chip(
                                backgroundColor: step == 3 ? Colors.green.shade100 : AppColors.gold,
                                label: Text(statusText, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _OrderTimeline(currentStep: step),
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

  int _getStepFromStatus(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return 0;
      case OrderStatus.preparing:
        return 1;
      case OrderStatus.ready:
        return 2;
      case OrderStatus.delivered:
        return 3;
      case OrderStatus.cancelled:
        return 0;
    }
  }

  String _getStatusText(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return 'تم الإرسال ⏳';
      case OrderStatus.preparing:
        return 'قيد التجهيز 📦';
      case OrderStatus.ready:
        return 'مع المندوب 🚚';
      case OrderStatus.delivered:
        return 'تم التسليم ✅';
      case OrderStatus.cancelled:
        return 'ملغي ❌';
    }
  }
}

class _OrderTimeline extends StatelessWidget {
  final int currentStep;
  const _OrderTimeline({required this.currentStep});

  @override
  Widget build(BuildContext context) {
    final steps = ['تم التأكيد', 'قيد التجهيز', 'مع المندوب', 'تم التسليم'];

    return Row(
      children: [
        for (int i = 0; i < steps.length; i++) ...[
          CircleAvatar(
            radius: 10,
            backgroundColor: i <= currentStep ? AppColors.ink : Colors.grey.shade400,
            child: i <= currentStep
                ? const Icon(Icons.check, size: 12, color: AppColors.gold)
                : null,
          ),
          if (i < steps.length - 1)
            Expanded(
              child: Container(
                height: 3,
                color: i < currentStep ? AppColors.ink : Colors.grey.shade300,
              ),
            ),
        ],
      ],
    );
  }
}
