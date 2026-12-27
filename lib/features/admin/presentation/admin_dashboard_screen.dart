import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../market/providers/market_providers.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsState = ref.watch(productsProvider);
    final products = productsState.value ?? [];
    final shopsCount = products.map((p) => p.shop).toSet().length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('لوحة إدارة النظام المشرف Super Admin'),
        actions: [
          IconButton(
            tooltip: 'الرئيسية',
            icon: const Icon(Icons.storefront),
            onPressed: () => context.go('/shop'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.ink,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ملخص إحصائيات منصة خِزانتي السحابية',
                  style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold, fontSize: 18),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _AdminMetric(label: 'المتاجر المشتركة', value: '$shopsCount متاجر'),
                    _AdminMetric(label: 'القطع المعروضة', value: '${products.length} قطعة'),
                    const _AdminMetric(label: 'عمولة المنصة', value: '8.5%'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          Text('طلبات توثيق وانضمام المتاجر الجديدة', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),

          Card(
            color: AppColors.stone,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: AppColors.ink,
                child: Icon(Icons.verified_user, color: AppColors.gold),
              ),
              title: const Text('متجر حَياك للملابس (جنين)', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const Text('تاريخ الطلب: اليوم • حالة السجل التجاري: مكتمل'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: Colors.green.shade800, foregroundColor: Colors.white),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('تم تفعيل وتوثيق متجر حَياك بنجاح!')),
                      );
                    },
                    child: const Text('قبول وتوثيق'),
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

class _AdminMetric extends StatelessWidget {
  final String label;
  final String value;
  const _AdminMetric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold, fontSize: 16)),
      ],
    );
  }
}
