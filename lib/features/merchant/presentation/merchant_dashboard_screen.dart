import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../basket/domain/order_model.dart';
import '../../basket/providers/orders_provider.dart';
import '../../market/providers/market_providers.dart';

class MerchantDashboardScreen extends ConsumerWidget {
  const MerchantDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersState = ref.watch(ordersProvider);
    final productsState = ref.watch(productsProvider);

    final ordersCount = ordersState.value?.where((o) => o.status == OrderStatus.pending).length ?? 0;
    final activeProducts = productsState.value ?? [];
    final salesTotal = ordersState.value?.fold<double>(0.0, (sum, o) => sum + o.totalAmount) ?? 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('لوحة تحكم التاجر'),
        actions: [
          IconButton(
            tooltip: 'الرجوع للمتجر',
            icon: const Icon(Icons.storefront),
            onPressed: () => context.go('/shop'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          // Header Store Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.ink,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const CircleAvatar(
                      radius: 24,
                      backgroundColor: AppColors.gold,
                      child: Icon(Icons.store, color: AppColors.ink),
                    ),
                    const SizedBox(width: 14),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'متجر نَسج للملابس',
                          style: TextStyle(
                            color: AppColors.gold,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'رام الله • موثّق ✅',
                          style: TextStyle(color: AppColors.cream, fontSize: 13),
                        ),
                      ],
                    ),
                  ],
                ),
                const Divider(color: Colors.white24, height: 28),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _StatItem(title: 'إجمالي المبيعات', value: '${salesTotal.toInt()} ₪'),
                    _StatItem(title: 'الطلبات الجديدة', value: '$ordersCount طلبات'),
                    _StatItem(title: 'المنتجات النشطة', value: '${activeProducts.length} قطعة'),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Quick Action Cards
          Row(
            children: [
              Expanded(
                child: Card(
                  color: AppColors.stone,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: ListTile(
                    leading: const Icon(Icons.receipt_long, color: AppColors.ink),
                    title: const Text('الطلبات', style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('$ordersCount جديدة'),
                    onTap: () => context.push('/merchant-orders'),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Card(
                  color: AppColors.stone,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: ListTile(
                    leading: const Icon(Icons.add_box_outlined, color: AppColors.ink),
                    title: const Text('إضافة قطعة', style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: const Text('مسح 3D'),
                    onTap: () => context.push('/merchant-add-product'),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('إدارة المخزون والمنتجات', style: Theme.of(context).textTheme.titleLarge),
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: AppColors.gold, foregroundColor: AppColors.ink),
                onPressed: () => context.push('/merchant-add-product'),
                icon: const Icon(Icons.add),
                label: const Text('إضافة قطعة'),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Dynamic Inventory Table
          Card(
            color: AppColors.stone,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'جدول كميات المخزون الحالية حسب القطع واللون',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      headingRowHeight: 40,
                      columns: const [
                        DataColumn(label: Text('اسم القطعة')),
                        DataColumn(label: Text('اللون')),
                        DataColumn(label: Text('S')),
                        DataColumn(label: Text('M')),
                        DataColumn(label: Text('L')),
                        DataColumn(label: Text('XL')),
                      ],
                      rows: [
                        for (final p in activeProducts)
                          DataRow(cells: [
                            DataCell(Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold))),
                            DataCell(Text(p.color)),
                            const DataCell(Text('5')),
                            const DataCell(Text('8')),
                            const DataCell(Text('3')),
                            const DataCell(Text('2')),
                          ]),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String title;
  final String value;
  const _StatItem({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold, fontSize: 16)),
      ],
    );
  }
}
