import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/bag_button.dart';
import '../../../core/widgets/garment_painter.dart';
import '../../market/domain/product.dart';
import '../../market/providers/market_providers.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final likes = ref.watch(favoritesProvider);
    final productsAsync = ref.watch(productsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('المفضلة وحقيبة الإطلالات'),
        actions: const [BagButton()],
      ),
      body: productsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.ink)),
        error: (err, _) => Center(child: Text('حدث خطأ: $err')),
        data: (allProducts) {
          final favProducts = allProducts.where((p) => likes.contains(p.id)).toList();

          if (favProducts.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.favorite_border, size: 80, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text('لم تقم بإضافة قطع للمفضلة بعد', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const Text('اضغط على رمز القلب عند تصفح القطع للحفظ هنا.'),
                  const SizedBox(height: 24),
                  FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: AppColors.ink, foregroundColor: AppColors.gold),
                    onPressed: () => context.go('/shop'),
                    child: const Text('تصفح المتجر'),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(18),
            itemCount: favProducts.length,
            itemBuilder: (context, index) {
              final product = favProducts[index];

              return Card(
                color: AppColors.stone,
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  leading: CustomPaint(
                    size: const Size.square(56),
                    painter: GarmentPainter(
                      pants: product.pants,
                      color: AppColors.shades[product.color] ?? AppColors.accentBlue,
                    ),
                  ),
                  title: Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${product.shop} • ${product.price.toInt()} ₪'),
                  onTap: () => context.push('/product/${product.id}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'أضف للسلة',
                        icon: const Icon(Icons.add_shopping_cart, color: AppColors.ink),
                        onPressed: () {
                          adjustBag(ref, ProductVariant(id: product.id, color: product.color, size: 'M'), 1);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('تمت إضافة ${product.name} للسلة')),
                          );
                        },
                      ),
                      IconButton(
                        tooltip: 'إزالة من المفضلة',
                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                        onPressed: () {
                          final current = ref.read(favoritesProvider);
                          ref.read(favoritesProvider.notifier).state = {...current}..remove(product.id);
                        },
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
}
