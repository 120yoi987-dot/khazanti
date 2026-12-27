import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/bag_button.dart';
import '../../../core/widgets/garment_painter.dart';
import '../../market/domain/product.dart';
import '../../market/providers/ai_outfit_provider.dart';
import '../../market/providers/market_providers.dart';

class ProductDetailsScreen extends ConsumerStatefulWidget {
  final int id;
  const ProductDetailsScreen({super.key, required this.id});

  @override
  ConsumerState<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends ConsumerState<ProductDetailsScreen> {
  String? color;
  String size = 'M';

  @override
  Widget build(BuildContext context) {
    final productsState = ref.watch(productsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('تفاصيل القطعة'),
        actions: const [BagButton()],
      ),
      body: productsState.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.ink)),
        error: (err, _) => Center(child: Text('حدث خطأ: $err')),
        data: (allProducts) {
          final product = allProducts.firstWhere(
            (p) => p.id == widget.id,
            orElse: () => allProducts.first,
          );

          color ??= product.color;
          final aiCombination = ref.watch(aiOutfitMatcherProvider(product));

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                height: 245,
                decoration: BoxDecoration(
                  color: AppColors.stone,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: CustomPaint(
                  painter: GarmentPainter(
                    pants: product.pants,
                    color: AppColors.shades[color] ?? AppColors.accentBlue,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '${product.name} • ${product.price.toInt()} ₪',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.ink,
                          ),
                    ),
                  ),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.ink,
                      side: const BorderSide(color: AppColors.ink),
                    ),
                    onPressed: () => context.push('/virtual-fitting?productId=${widget.id}'),
                    icon: const Icon(Icons.threed_rotation),
                    label: const Text('قياس 3D'),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'متجر ${product.shop}',
                style: const TextStyle(fontSize: 16, color: Colors.black54),
              ),
              const SizedBox(height: 12),
              Text(
                product.description,
                style: const TextStyle(fontSize: 14, color: Colors.black87, height: 1.4),
              ),
              const SizedBox(height: 18),

              // 🪄 AI OUTFIT MATCHER BANNER
              if (aiCombination != null) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.ink,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.auto_awesome, color: AppColors.gold, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'اقتراح تنسيق خِزانتي AI (تطابق ${aiCombination.matchScorePercentage}%)',
                            style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        aiCombination.styleReasoning,
                        style: const TextStyle(color: AppColors.cream, fontSize: 12, height: 1.4),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'طقم كامل: ${aiCombination.totalPrice.toInt()} ₪',
                            style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold),
                          ),
                          FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.gold,
                              foregroundColor: AppColors.ink,
                            ),
                            onPressed: () {
                              adjustBag(
                                ref,
                                ProductVariant(id: aiCombination.top.id, color: aiCombination.top.color, size: 'M'),
                                1,
                              );
                              adjustBag(
                                ref,
                                ProductVariant(id: aiCombination.pants.id, color: aiCombination.pants.color, size: 'M'),
                                1,
                              );
                              context.push('/bag');
                            },
                            child: const Text('أضف الطقم كاملاً'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
              ],

              Text('اللون • $color', style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final e in AppColors.shades.entries)
                    IconButton(
                      tooltip: e.key,
                      onPressed: () => setState(() => color = e.key),
                      icon: CircleAvatar(
                        radius: 17,
                        backgroundColor: e.value,
                        child: e.key == color
                            ? const Icon(Icons.check, color: Colors.white, size: 18)
                            : null,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              const Text('المقاس', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final v in product.availableSizes)
                    ChoiceChip(
                      label: Text(v),
                      selectedColor: AppColors.gold,
                      selected: v == size,
                      onSelected: (_) => setState(() => size = v),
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
                onPressed: () {
                  adjustBag(
                    ref,
                    ProductVariant(id: widget.id, color: color!, size: size),
                    1,
                  );
                  context.push('/bag');
                },
                child: const Text(
                  'أضف للسلة',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
