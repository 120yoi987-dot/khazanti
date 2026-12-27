import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../basket/domain/order_model.dart';
import '../../basket/providers/orders_provider.dart';

class CourierDeliveryScreen extends ConsumerWidget {
  const CourierDeliveryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersState = ref.watch(ordersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('تطبيق مندوب التوصيل 🚚'),
        actions: [
          IconButton(
            tooltip: 'الرئيسية',
            icon: const Icon(Icons.storefront),
            onPressed: () => context.go('/shop'),
          ),
        ],
      ),
      body: ordersState.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.ink)),
        error: (err, _) => Center(child: Text('حدث خطأ: $err')),
        data: (orders) {
          final deliveryTasks = orders.where((o) => o.status == OrderStatus.ready || o.status == OrderStatus.preparing).toList();

          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              // Courier Header Banner
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.ink,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 28,
                      backgroundColor: AppColors.gold,
                      child: Icon(Icons.two_wheeler, color: AppColors.ink, size: 30),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'المندوب: طارق أحمد',
                          style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold, fontSize: 18),
                        ),
                        Text(
                          'المنطقة: رام الله والبيرة • ${deliveryTasks.length} شحنة جارية',
                          style: const TextStyle(color: AppColors.cream, fontSize: 13),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              Text('الشحنات الجاهزة للتجميع والتسليم', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),

              if (deliveryTasks.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: Text('لا توجد شحنات جارية لمندوب التوصيل حالياً')),
                ),

              for (final order in deliveryTasks)
                Card(
                  color: AppColors.stone,
                  elevation: 0,
                  margin: const EdgeInsets.only(bottom: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('طلب ${order.id}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.ink)),
                            Chip(
                              backgroundColor: AppColors.gold,
                              label: Text('${order.totalAmount.toInt()} ₪ (مطلوب للتحصيل)', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.person_outline, size: 16, color: AppColors.ink),
                            const SizedBox(width: 4),
                            Text('الزبون: ${order.customerName}'),
                          ],
                        ),
                        Row(
                          children: [
                            const Icon(Icons.location_on_outlined, size: 16, color: AppColors.ink),
                            const SizedBox(width: 4),
                            Text('العنوان: ${order.city}'),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('تم فتح مسار الخريطة GPS للوصول لـ ${order.city}')),
                                  );
                                },
                                icon: const Icon(Icons.navigation_outlined),
                                label: const Text('توجيه GPS'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: FilledButton.icon(
                                style: FilledButton.styleFrom(backgroundColor: Colors.green.shade800, foregroundColor: Colors.white),
                                onPressed: () {
                                  ref.read(ordersProvider.notifier).updateStatus(order.id, OrderStatus.delivered);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('تم تأكيد تسليم الشحنة وتحصيل المبلغ بنجاح!')),
                                  );
                                },
                                icon: const Icon(Icons.check_circle),
                                label: const Text('تأكيد التسليم'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
