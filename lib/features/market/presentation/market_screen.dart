import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/notifications/notification_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_walkthrough_overlay.dart';
import '../../../core/widgets/bag_button.dart';
import '../../../core/widgets/garment_painter.dart';
import '../../../core/widgets/voice_assistant_dialog.dart';
import '../domain/product.dart';
import '../providers/market_providers.dart';

class MarketScreen extends ConsumerStatefulWidget {
  const MarketScreen({super.key});

  @override
  ConsumerState<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends ConsumerState<MarketScreen> {
  int _currentTab = 0;
  String? _selectedShop;
  String _searchQuery = '';
  bool _showWalkthrough = false;

  @override
  Widget build(BuildContext context) {
    final likes = ref.watch(favoritesProvider);
    final selectedCity = ref.watch(selectedCityProvider);
    final accountType = ref.watch(userAccountTypeProvider);
    final productsState = ref.watch(productsProvider);
    final notifications = ref.watch(notificationProvider);
    final unreadNotifs = notifications.where((n) => !n.isRead).length;

    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            leading: Padding(
              padding: const EdgeInsets.all(10),
              child: Image.asset('assets/icon.png'),
            ),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('خِزانتي', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                GestureDetector(
                  onTap: () => context.push('/city-select'),
                  child: Row(
                    children: [
                      Text(
                        selectedCity ?? 'اختيار المدينة',
                        style: const TextStyle(fontSize: 12, color: Colors.black54),
                      ),
                      const Icon(Icons.arrow_drop_down, size: 16, color: Colors.black54),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              // 💡 App Walkthrough Action Trigger
              IconButton(
                tooltip: 'الجولة التعرفية 💡',
                onPressed: () => setState(() => _showWalkthrough = true),
                icon: const Icon(Icons.lightbulb_outline, color: AppColors.ink),
              ),

              // 🔔 Interactive Notification Bell Action
              IconButton(
                tooltip: 'التنبيهات والإشعارات',
                onPressed: () => context.push('/notifications'),
                icon: Stack(
                  children: [
                    const Icon(Icons.notifications_none, size: 26, color: AppColors.ink),
                    if (unreadNotifs > 0)
                      Positioned(
                        right: 0,
                        top: 0,
                        child: CircleAvatar(
                          radius: 8,
                          backgroundColor: Colors.red,
                          child: Text(
                            '$unreadNotifs',
                            style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (accountType == 'merchant')
                IconButton(
                  tooltip: 'لوحة التاجر',
                  icon: const Icon(Icons.storefront),
                  onPressed: () => context.push('/merchant-dashboard'),
                ),
              IconButton(
                tooltip: 'المفضلة',
                onPressed: () => context.push('/favorites'),
                icon: Icon(likes.isNotEmpty ? Icons.favorite : Icons.favorite_border, color: likes.isNotEmpty ? Colors.red : AppColors.ink),
              ),
              const BagButton(),
            ],
          ),
          body: productsState.when(
            loading: () => const Center(child: CircularProgressIndicator(color: AppColors.ink)),
            error: (err, _) => Center(child: Text('حدث خطأ في جلب المنتجات: $err')),
            data: (allProducts) {
              final filteredProducts = allProducts.where((p) {
                final matchShop = _selectedShop == null || p.shop == _selectedShop;
                final cleanQuery = _searchQuery.replaceAll(RegExp(r'[ً-ْ]'), '').toLowerCase();
                final cleanName = p.name.replaceAll(RegExp(r'[ً-ْ]'), '').toLowerCase();
                final cleanShopName = p.shop.replaceAll(RegExp(r'[ً-ْ]'), '').toLowerCase();
                final matchSearch = _searchQuery.isEmpty || cleanName.contains(cleanQuery) || cleanShopName.contains(cleanQuery);
                return matchShop && matchSearch;
              }).toList();

              final availableShops = allProducts.map((p) => p.shop).toSet().toList();

              return ListView(
                padding: const EdgeInsets.all(18),
                children: [
                  // Search Field
                  TextField(
                    onChanged: (v) => setState(
                      () => _searchQuery = v.trim(),
                    ),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: AppColors.stone,
                      hintText: 'ابحث عن قطعة أو محل...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'البحث الصوتي الذكي 🎙️',
                            icon: const Icon(Icons.mic, color: AppColors.ink),
                            onPressed: () {
                              showVoiceAssistantDialog(context, (query) {
                                setState(() => _searchQuery = query);
                              });
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.tune),
                            onPressed: () => _showFilterModal(context),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Stores Stories & Daily Trend Updates
                  SizedBox(
                    height: 90,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        for (final shop in availableShops)
                          Padding(
                            padding: const EdgeInsets.only(left: 12),
                            child: GestureDetector(
                              onTap: () => context.push('/shop-details/$shop'),
                              child: Column(
                                children: [
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 250),
                                    padding: const EdgeInsets.all(3),
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: LinearGradient(colors: [AppColors.gold, AppColors.ink]),
                                    ),
                                    child: const CircleAvatar(
                                      radius: 26,
                                      backgroundColor: AppColors.stone,
                                      child: Icon(Icons.store, color: AppColors.ink, size: 24),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(shop, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Daily Outfit Banner & 3D Fitting Entry
                  if (_searchQuery.isEmpty && _selectedShop == null) ...[
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.ink,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'إطلالة اليوم 3D',
                                  style: TextStyle(
                                    color: AppColors.gold,
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const Text(
                                  'طقم متناسق من محلّين معاً',
                                  style: TextStyle(color: AppColors.cream),
                                ),
                                const SizedBox(height: 14),
                                Row(
                                  children: [
                                    FilledButton(
                                      style: FilledButton.styleFrom(
                                        backgroundColor: AppColors.gold,
                                        foregroundColor: AppColors.ink,
                                      ),
                                      onPressed: () {
                                        if (allProducts.length >= 2) {
                                          for (final i in [0, 1]) {
                                            adjustBag(
                                              ref,
                                              ProductVariant(
                                                id: allProducts[i].id,
                                                color: allProducts[i].color,
                                                size: 'M',
                                              ),
                                              1,
                                            );
                                          }
                                          context.push('/bag');
                                        }
                                      },
                                      child: const Text('أضف الطقم • M • 195 ₪'),
                                    ),
                                    const SizedBox(width: 8),
                                    IconButton.filledTonal(
                                      tooltip: 'قياس افتراضي 3D',
                                      onPressed: () => context.push('/virtual-fitting'),
                                      icon: const Icon(Icons.threed_rotation),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            width: 92,
                            height: 145,
                            child: Stack(
                              children: [
                                Positioned(
                                  bottom: 0,
                                  left: 0,
                                  child: CustomPaint(
                                    size: const Size.square(87),
                                    painter: GarmentPainter(pants: true, color: AppColors.shades['كحلي']!),
                                  ),
                                ),
                                Positioned(
                                  top: 0,
                                  right: 0,
                                  child: CustomPaint(
                                    size: const Size.square(86),
                                    painter: GarmentPainter(pants: false, color: AppColors.shades['طوبي']!),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Shop categories & Store detail button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'تسوّق حسب المحل',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      if (_selectedShop != null)
                        TextButton.icon(
                          onPressed: () => context.push('/shop-details/$_selectedShop'),
                          icon: const Icon(Icons.storefront, size: 18),
                          label: Text('صفحة متجر $_selectedShop'),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final name in [null, ...availableShops])
                        ChoiceChip(
                          showCheckmark: false,
                          selectedColor: AppColors.gold,
                          label: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(name ?? 'الكل'),
                              if (name != null) const SizedBox(width: 4),
                              if (name != null)
                                InkWell(
                                  onTap: () => context.push('/shop-details/$name'),
                                  child: const Icon(Icons.open_in_new, size: 14, color: AppColors.ink),
                                ),
                            ],
                          ),
                          selected: name == _selectedShop,
                          onSelected: (_) => setState(() => _selectedShop = name),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  if (filteredProducts.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: Text('لا توجد قطع مطابقة للبحث حالياً')),
                    ),

                  for (final product in filteredProducts)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(
                        color: AppColors.stone,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(14),
                          leading: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: AppColors.cream,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: CustomPaint(
                              size: const Size.square(54),
                              painter: GarmentPainter(
                                pants: product.pants,
                                color: AppColors.shades[product.color] ?? AppColors.accentBlue,
                              ),
                            ),
                          ),
                          title: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  product.name,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.ink),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: AppColors.ink,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '${product.price.toInt()} ₪',
                                  style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold, fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Row(
                              children: [
                                const Icon(Icons.storefront, size: 14, color: Colors.black54),
                                const SizedBox(width: 4),
                                Text('متجر ${product.shop}', style: const TextStyle(color: Colors.black87, fontSize: 12)),
                                const SizedBox(width: 10),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.gold.withValues(alpha: 0.3),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text('3D جاهز 👕', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.ink)),
                                ),
                              ],
                            ),
                          ),
                          onTap: () => context.push('/product/${product.id}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'تجربة 3D',
                                icon: const Icon(Icons.threed_rotation, color: AppColors.ink),
                                onPressed: () => context.push('/virtual-fitting?productId=${product.id}'),
                              ),
                              IconButton(
                                tooltip: 'حفظ القطعة',
                                icon: Icon(
                                  likes.contains(product.id) ? Icons.favorite : Icons.favorite_outline,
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
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _currentTab,
            onDestinationSelected: (index) {
              setState(() => _currentTab = index);
              if (index == 1) context.push('/virtual-fitting');
              if (index == 2) context.push('/bag');
              if (index == 3) context.push('/profile');
            },
            destinations: const [
              NavigationDestination(icon: Icon(Icons.storefront_outlined), label: 'الرئيسية'),
              NavigationDestination(icon: Icon(Icons.accessibility_new_outlined), label: 'قياس 3D'),
              NavigationDestination(icon: Icon(Icons.shopping_bag_outlined), label: 'السلة'),
              NavigationDestination(icon: Icon(Icons.person_outline), label: 'حسابي'),
            ],
          ),
        ),

        // OVERLAY WALKTHROUGH LAYER
        if (_showWalkthrough)
          AppWalkthroughOverlay(
            onCompleted: () => setState(() => _showWalkthrough = false),
          ),
      ],
    );
  }

  void _showFilterModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cream,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('فلترة وتصفية النتائج', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              const Text('السعر: حتى 200 ₪'),
              Slider(value: 150, min: 50, max: 300, activeColor: AppColors.ink, onChanged: (_) {}),
              const SizedBox(height: 12),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: AppColors.ink, foregroundColor: AppColors.gold),
                onPressed: () => Navigator.pop(context),
                child: const Text('تطبيق الفلتر'),
              ),
            ],
          ),
        );
      },
    );
  }
}
