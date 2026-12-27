import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/bag_button.dart';
import '../../../core/widgets/garment_painter.dart';
import '../../market/providers/market_providers.dart';
import '../providers/shops_provider.dart';

class ShopDetailsScreen extends ConsumerStatefulWidget {
  final String shopName;
  const ShopDetailsScreen({super.key, required this.shopName});

  @override
  ConsumerState<ShopDetailsScreen> createState() => _ShopDetailsScreenState();
}

class _ShopDetailsScreenState extends ConsumerState<ShopDetailsScreen> {
  final _reviewController = TextEditingController();
  double _userRating = 5.0;

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productsState = ref.watch(productsProvider);
    final likes = ref.watch(favoritesProvider);
    final reviewsAsync = ref.watch(shopReviewsProvider(widget.shopName));
    final followState = ref.watch(shopFollowProvider);
    final isFollowing = followState.contains(widget.shopName);

    return Scaffold(
      body: productsState.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.ink)),
        error: (err, _) => Center(child: Text('حدث خطأ: $err')),
        data: (allProducts) {
          final shopProducts = allProducts.where((p) => p.shop == widget.shopName).toList();

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 180,
                pinned: true,
                actions: const [BagButton()],
                flexibleSpace: FlexibleSpaceBar(
                  title: Text('متجر ${widget.shopName}', style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.bold)),
                  background: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.gold, AppColors.stone],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    child: const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircleAvatar(
                            radius: 36,
                            backgroundColor: AppColors.ink,
                            child: Icon(Icons.store, size: 40, color: AppColors.gold),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.star, color: Colors.amber, size: 20),
                                  SizedBox(width: 4),
                                  Text('4.9 (128 تقييم)', style: TextStyle(fontWeight: FontWeight.bold)),
                                ],
                              ),
                              SizedBox(height: 4),
                              Text('رام الله • شارع الإرسال', style: TextStyle(color: Colors.black54)),
                            ],
                          ),
                          FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: isFollowing ? AppColors.stone : AppColors.ink,
                              foregroundColor: isFollowing ? AppColors.ink : AppColors.gold,
                            ),
                            onPressed: () {
                              ref.read(shopFollowProvider.notifier).toggleFollow(widget.shopName);
                            },
                            icon: Icon(isFollowing ? Icons.check : Icons.add),
                            label: Text(isFollowing ? 'مُتابَع' : 'متابعة'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => context.push('/chat/${widget.shopName}'),
                              icon: const Icon(Icons.chat_outlined),
                              label: const Text('تواصل مع المحل'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () {
                                _showAddFeedbackModal(context);
                              },
                              icon: const Icon(Icons.rate_review_outlined),
                              label: const Text('كتابة تقييم / فيدباك'),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 32),
                      Text(
                        'منتجات ${widget.shopName} (${shopProducts.length})',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),

              if (shopProducts.isEmpty)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: Text('لا توجد منتجات معروضة لهذا المتجر حالياً')),
                  ),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final product = shopProducts[index];

                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                        child: Card(
                          color: AppColors.stone,
                          elevation: 0,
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
                            subtitle: Text('${product.price.toInt()} ₪'),
                            onTap: () => context.push('/product/${product.id}'),
                            trailing: IconButton(
                              icon: Icon(
                                likes.contains(product.id) ? Icons.favorite : Icons.favorite_border,
                                color: likes.contains(product.id) ? Colors.red : AppColors.ink,
                              ),
                              onPressed: () {
                                final current = ref.read(favoritesProvider);
                                ref.read(favoritesProvider.notifier).state =
                                    current.contains(product.id)
                                        ? ({...current}..remove(product.id))
                                        : {...current, product.id};
                              },
                            ),
                          ),
                        ),
                      );
                    },
                    childCount: shopProducts.length,
                  ),
                ),

              // Store Customer Reviews & Feedback Section
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Divider(height: 32),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'تقييمات وآراء الزبائن ⭐',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          TextButton(
                            onPressed: () => _showAddFeedbackModal(context),
                            child: const Text('إضافة تقييم'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      reviewsAsync.when(
                        loading: () => const CircularProgressIndicator(color: AppColors.ink),
                        error: (err, _) => Text('خطأ في تحميل التقييمات: $err'),
                        data: (reviews) {
                          if (reviews.isEmpty) {
                            return const Text('لا توجد تقييمات سابقة لهذا المتجر. كن أول من يقيّم!');
                          }
                          return Column(
                            children: [
                              for (final rev in reviews)
                                Card(
                                  color: AppColors.stone,
                                  elevation: 0,
                                  margin: const EdgeInsets.only(bottom: 10),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                  child: ListTile(
                                    leading: const CircleAvatar(
                                      backgroundColor: AppColors.ink,
                                      child: Icon(Icons.person, color: AppColors.gold, size: 20),
                                    ),
                                    title: Row(
                                      children: [
                                        Text(rev.userName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                        const Spacer(),
                                        const Icon(Icons.star, color: Colors.amber, size: 16),
                                        Text(' ${rev.rating}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                      ],
                                    ),
                                    subtitle: Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: Text(rev.comment, style: const TextStyle(fontSize: 13)),
                                    ),
                                  ),
                                ),
                            ],
                          );
                        },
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

  void _showAddFeedbackModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cream,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 24,
                right: 24,
                top: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('إضافة تقييم وفيدباك لمتجر ${widget.shopName}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (int i = 1; i <= 5; i++)
                        IconButton(
                          icon: Icon(
                            i <= _userRating ? Icons.star : Icons.star_border,
                            color: Colors.amber,
                            size: 32,
                          ),
                          onPressed: () {
                            setModalState(() => _userRating = i.toDouble());
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _reviewController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: 'اكتب انطباعك عن جودة الملائمات، سرعة التوصيل، ودقة المقاسات...',
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: AppColors.ink, foregroundColor: AppColors.gold),
                    onPressed: () async {
                      if (_reviewController.text.trim().isNotEmpty) {
                        await ref.read(shopsRepositoryProvider).addReview(
                              shopName: widget.shopName,
                              rating: _userRating,
                              comment: _reviewController.text.trim(),
                            );
                        ref.invalidate(shopReviewsProvider(widget.shopName));
                        _reviewController.clear();
                        if (context.mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('تم نشر تقييمك بنجاح!')),
                          );
                        }
                      }
                    },
                    child: const Text('نشر التقييم'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
