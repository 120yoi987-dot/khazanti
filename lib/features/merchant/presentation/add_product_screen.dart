import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../market/providers/market_providers.dart';

class AddProductScreen extends ConsumerStatefulWidget {
  const AddProductScreen({super.key});

  @override
  ConsumerState<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends ConsumerState<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool isPants = false;
  String selectedColor = 'طوبي';
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إضافة منتج جديد للمتجر'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Image/3D scan upload box
            GestureDetector(
              onTap: () {},
              child: Container(
                height: 160,
                decoration: BoxDecoration(
                  color: AppColors.stone,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.ink.withValues(alpha: 0.3), width: 1.5),
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_a_photo_outlined, size: 48, color: AppColors.ink),
                    SizedBox(height: 8),
                    Text('التقط صور القطعة من الأمام والخلف (تحويل تلقائي لـ 3D)', style: TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                hintText: 'اسم القطعة (مثال: قميص كتّان صيفي)',
                prefixIcon: Icon(Icons.checkroom),
              ),
              validator: (v) => v == null || v.trim().isEmpty ? 'يرجى كتابة اسم القطعة' : null,
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                hintText: 'السعر بالشيقل (₪)',
                prefixIcon: Icon(Icons.attach_money),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'يرجى كتابة السعر';
                if (double.tryParse(v.trim()) == null) return 'أدخل درقماً صحيحاً';
                return null;
              },
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'وصف المنتج، نوع القماش، وبلد التصنيع...',
              ),
              validator: (v) => v == null || v.trim().isEmpty ? 'يرجى إضافة وصف للمنتج' : null,
            ),
            const SizedBox(height: 16),

            const Text('نوع القطعة', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              children: [
                ChoiceChip(
                  label: const Text('قميص / سترة'),
                  selected: !isPants,
                  selectedColor: AppColors.gold,
                  onSelected: (_) => setState(() => isPants = false),
                ),
                const SizedBox(width: 12),
                ChoiceChip(
                  label: const Text('بنطلون / تنورة'),
                  selected: isPants,
                  selectedColor: AppColors.gold,
                  onSelected: (_) => setState(() => isPants = true),
                ),
              ],
            ),
            const SizedBox(height: 16),

            const Text('اللون الرئيسي', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final colorName in AppColors.shades.keys)
                  ChoiceChip(
                    label: Text(colorName),
                    selected: colorName == selectedColor,
                    selectedColor: AppColors.gold,
                    onSelected: (_) => setState(() => selectedColor = colorName),
                  ),
              ],
            ),
            const SizedBox(height: 24),

            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.ink,
                foregroundColor: AppColors.gold,
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: _isSaving
                  ? null
                  : () async {
                      if (_formKey.currentState!.validate()) {
                        setState(() => _isSaving = true);
                        final success = await ref.read(productsProvider.notifier).addProduct(
                              name: _nameController.text.trim(),
                              shop: 'متجري',
                              price: double.parse(_priceController.text.trim()),
                              pants: isPants,
                              color: selectedColor,
                              description: _descriptionController.text.trim(),
                              sizes: ['S', 'M', 'L', 'XL'],
                            );
                        setState(() => _isSaving = false);
                        if (mounted && success) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('تم حفظ ونشر المنتج في المتجر بنجاح!')),
                          );
                          context.pop();
                        }
                      }
                    },
              child: _isSaving
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(color: AppColors.gold, strokeWidth: 2),
                    )
                  : const Text('حفظ ونشر القطعة', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}
