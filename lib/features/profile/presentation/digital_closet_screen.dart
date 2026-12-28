import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';

class DigitalClosetScreen extends StatefulWidget {
  const DigitalClosetScreen({super.key});

  @override
  State<DigitalClosetScreen> createState() => _DigitalClosetScreenState();
}

class _DigitalClosetScreenState extends State<DigitalClosetScreen> {
  final List<Map<String, String>> myOwnedClothes = [
    {'name': 'بنطلون جينز أزرق', 'type': 'بنطلون', 'color': 'كحلي'},
    {'name': 'حذاء كاجوال أبيض', 'type': 'أحذية', 'color': 'أبيض'},
    {'name': 'سترة شتوية سوداء', 'type': 'سترة', 'color': 'أسود'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('خِزانتي الرقمية - ملابسي التي أملكها 👔'),
        actions: [
          IconButton(
            tooltip: 'إضافة قطعة من خزانتي',
            icon: const Icon(Icons.add_a_photo_outlined),
            onPressed: _showAddOwnedGarmentDialog,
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
                const Row(
                  children: [
                    Icon(Icons.dry_cleaning, color: AppColors.gold, size: 28),
                    SizedBox(width: 10),
                    Text(
                      'خِزانتك الشخصية الرقمية',
                      style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'أضف الملابس التي تملكها في المنزل، وسيقوم التطبيق بتنسيق قطع المتاجر الجديدة مع ملابسك في غرفة القياس 3D!',
                  style: TextStyle(color: AppColors.cream, fontSize: 13, height: 1.4),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: AppColors.gold, foregroundColor: AppColors.ink),
                  onPressed: _showAddOwnedGarmentDialog,
                  icon: const Icon(Icons.add),
                  label: const Text('إضافة قطعة من خزانتي'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'قطعك المسجلة (${myOwnedClothes.length})',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          for (final item in myOwnedClothes)
            Card(
              color: AppColors.stone,
              elevation: 0,
              margin: const EdgeInsets.only(bottom: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.cream,
                  child: Icon(Icons.checkroom, color: AppColors.ink),
                ),
                title: Text(item['name']!, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('النوع: ${item['type']} • اللون: ${item['color']}'),
                trailing: FilledButton.tonal(
                  onPressed: () => context.push('/virtual-fitting'),
                  child: const Text('تنسيق 3D مع المتاجر'),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showAddOwnedGarmentDialog() {
    final nameCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.cream,
        title: const Text('إضافة قطعة ملابس من خزانتي المنزلية'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(hintText: 'اسم القطعة (مثال: بنطلون جينز واسع)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.ink, foregroundColor: AppColors.gold),
            onPressed: () {
              if (nameCtrl.text.trim().isNotEmpty) {
                setState(() {
                  myOwnedClothes.add({'name': nameCtrl.text.trim(), 'type': 'قطع عامة', 'color': 'أصلي'});
                });
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('تمت إضافة القطعة لخزانتك الرقمية بنجاح!')),
                );
              }
            },
            child: const Text('حفظ القطعة'),
          ),
        ],
      ),
    );
  }
}
