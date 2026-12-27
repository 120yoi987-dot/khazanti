import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/garment_painter.dart';
import '../../market/data/mock_products.dart';
import '../../market/providers/market_providers.dart';
import '../domain/order_model.dart';
import '../providers/coupon_provider.dart';
import '../providers/orders_provider.dart';

class BasketScreen extends ConsumerStatefulWidget {
  const BasketScreen({super.key});

  @override
  ConsumerState<BasketScreen> createState() => _BasketScreenState();
}

class _BasketScreenState extends ConsumerState<BasketScreen> {
  final _couponController = TextEditingController();

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(bagProvider);
    final pickup = ref.watch(pickupOptionProvider);
    final selectedCity = ref.watch(selectedCityProvider) ?? 'رام الله والبيرة';
    final appliedCoupon = ref.watch(appliedCouponProvider);

    final sum = items.entries.fold(
      0.0,
      (a, e) => a + mockProducts[e.key.id].price * e.value,
    );

    final couponDiscount = appliedCoupon != null ? appliedCoupon.calculateDiscount(sum) : 0.0;
    final deliveryCost = pickup ? 0.0 : 15.0;
    final grandTotal = (sum - couponDiscount + (items.isEmpty ? 0.0 : deliveryCost)).clamp(0.0, double.infinity);

    return Scaffold(
      appBar: AppBar(title: const Text('سلّة التسوق')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.all(40),
              child: Column(
                children: [
                  const Icon(Icons.shopping_bag_outlined, size: 80, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text('سلّتك فارغة حالياً', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  const Text('تصفح المحلات ونسق إطلالتك المفضلة وأضفها للسلة.'),
                  const SizedBox(height: 24),
                  FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: AppColors.ink, foregroundColor: AppColors.gold),
                    onPressed: () => context.go('/shop'),
                    child: const Text('تصفّح المحلات'),
                  ),
                ],
              ),
            )
          else ...[
            for (final shop in items.keys.map((k) => mockProducts[k.id].shop).toSet()) ...[
              Text(
                'متجر $shop',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              for (final k in items.keys.where((k) => mockProducts[k.id].shop == shop))
                Card(
                  color: AppColors.stone,
                  elevation: 0,
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Column(
                    children: [
                      ListTile(
                        title: Text(mockProducts[k.id].name, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('${k.color} • ${k.size}'),
                        leading: CustomPaint(
                          size: const Size.square(48),
                          painter: GarmentPainter(
                            pants: mockProducts[k.id].pants,
                            color: AppColors.shades[k.color] ?? AppColors.accentBlue,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        child: Row(
                          children: [
                            IconButton(
                              tooltip: 'زيادة',
                              onPressed: () => adjustBag(ref, k, 1),
                              icon: const Icon(Icons.add_circle_outline),
                            ),
                            Text('${items[k]}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            IconButton(
                              tooltip: 'تقليل',
                              onPressed: () => adjustBag(ref, k, -1),
                              icon: Icon(
                                items[k] == 1 ? Icons.delete_outline : Icons.remove_circle_outline,
                                color: items[k] == 1 ? Colors.red : AppColors.ink,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '${(items[k]! * mockProducts[k.id].price).toInt()} ₪  ',
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
            ],

            const Divider(height: 32),

            // Coupon Code Field
            Card(
              color: AppColors.stone,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _couponController,
                        textCapitalization: TextCapitalization.characters,
                        decoration: InputDecoration(
                          hintText: 'كوبون الخصم (مثال: KHAZANTI20)',
                          prefixIcon: const Icon(Icons.confirmation_number_outlined),
                          border: InputBorder.none,
                          suffixIcon: appliedCoupon != null
                              ? IconButton(
                                  icon: const Icon(Icons.clear, color: Colors.red),
                                  onPressed: () {
                                    ref.read(appliedCouponProvider.notifier).removeCoupon();
                                    _couponController.clear();
                                  },
                                )
                              : null,
                        ),
                      ),
                    ),
                    FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: AppColors.ink, foregroundColor: AppColors.gold),
                      onPressed: () {
                        final success = ref.read(appliedCouponProvider.notifier).applyCoupon(_couponController.text);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              success
                                  ? 'تم تطبيق الكوبون ${appliedCoupon?.code ?? ""} بنجاح!'
                                  : 'كوبون الخصم غير صحيح أو منتهي',
                            ),
                          ),
                        );
                      },
                      child: const Text('تطبيق'),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Delivery & Address option
            Card(
              color: AppColors.stone,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.location_on, color: AppColors.ink),
                      title: Text('عنوان التوصيل ($selectedCity)'),
                      trailing: TextButton(
                        onPressed: () => context.push('/city-select'),
                        child: const Text('تغيير'),
                      ),
                    ),
                    SwitchListTile(
                      title: const Text('استلام مباشر من المحلات'),
                      subtitle: Text(pickup ? 'مجاني (بدون رسوم توصيل)' : 'توصيل موحّد • 15 ₪'),
                      value: pickup,
                      onChanged: (v) => ref.read(pickupOptionProvider.notifier).state = v,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Price Breakdown Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.ink,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('مجموع القطع:', style: TextStyle(color: AppColors.cream)),
                      Text('${sum.toInt()} ₪', style: const TextStyle(color: AppColors.gold)),
                    ],
                  ),
                  if (appliedCoupon != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('خصم الكوبون (${appliedCoupon.code}):', style: const TextStyle(color: Colors.greenAccent)),
                        Text('-${couponDiscount.toInt()} ₪', style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('التوصيل الموّحد:', style: TextStyle(color: AppColors.cream)),
                      Text(pickup ? 'مجاني' : '15 ₪', style: const TextStyle(color: AppColors.gold)),
                    ],
                  ),
                  const Divider(color: Colors.white24, height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('الإجمالي النهائي:', style: TextStyle(color: AppColors.cream, fontSize: 18, fontWeight: FontWeight.bold)),
                      Text('${grandTotal.toInt()} ₪', style: const TextStyle(color: AppColors.gold, fontSize: 22, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.gold,
                foregroundColor: AppColors.ink,
                minimumSize: const Size.fromHeight(54),
              ),
              onPressed: () => _showCheckoutDialog(context, ref, grandTotal, selectedCity),
              child: const Text('متابعة إتمام الطلب والدفع', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ],
        ],
      ),
    );
  }

  void _showCheckoutDialog(BuildContext context, WidgetRef ref, double total, String city) {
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
              const Text('اختر طريقة الدفع', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.money, color: Colors.green),
                title: const Text('الدفع نقداً عند الاستلام'),
                onTap: () {
                  Navigator.pop(context);
                  _processOrder(context, ref, total, city, 'الدفع عند الاستلام');
                },
              ),
              ListTile(
                leading: const Icon(Icons.credit_card, color: AppColors.ink),
                title: const Text('البطاقة البنكية / الفيزا'),
                onTap: () {
                  Navigator.pop(context);
                  _processOrder(context, ref, total, city, 'بطاقة بنكية / فيزا');
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _processOrder(
    BuildContext context,
    WidgetRef ref,
    double total,
    String city,
    String paymentMethod,
  ) async {
    final items = ref.read(bagProvider);
    final pickup = ref.read(pickupOptionProvider);

    final orderItems = items.entries.map((e) {
      final product = mockProducts[e.key.id];
      return OrderItem(
        product: product,
        color: e.key.color,
        size: e.key.size,
        quantity: e.value,
        unitPrice: product.price,
      );
    }).toList();

    final order = OrderModel(
      id: 'ORD-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      customerName: 'مستخدم خِزانتي',
      city: city,
      items: orderItems,
      deliveryFee: pickup ? 0.0 : 15.0,
      totalAmount: total,
      status: OrderStatus.pending,
      paymentMethod: paymentMethod,
      createdAt: DateTime.now(),
    );

    await ref.read(ordersProvider.notifier).placeOrder(order);
    clearBag(ref);

    if (context.mounted) {
      _orderSuccess(context);
    }
  }

  void _orderSuccess(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.cream,
        title: const Text('🎉 تم إرسال الطلب بنجاح!'),
        content: const Text('تم تحويل طلباتك للمحلات المعنية وسيتواصل معك المندوب قريباً.'),
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.ink, foregroundColor: AppColors.gold),
            onPressed: () {
              Navigator.pop(context);
              context.go('/shop');
            },
            child: const Text('العودة للرئيسية'),
          ),
        ],
      ),
    );
  }
}
