import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/domain/user_model.dart';
import '../../auth/providers/auth_provider.dart';
import '../../market/providers/market_providers.dart';
import '../providers/wallet_provider.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    final user = authState.value;
    final selectedCity = ref.watch(selectedCityProvider);
    final wallet = ref.watch(walletProvider);

    final displayName = user?.name ?? 'حسن عثمان';
    final userRoleText = user?.role == UserRole.merchant
        ? 'تاجر (${user?.storeName})'
        : (user?.role == UserRole.customer ? 'زبون مسجّل' : 'زائر');

    return Scaffold(
      appBar: AppBar(
        title: const Text('الملف الشخصي والحساب'),
        actions: [
          IconButton(
            tooltip: 'مركز المساعدة',
            icon: const Icon(Icons.help_outline),
            onPressed: () => context.push('/help-center'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // User Header Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.stone,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 32,
                  backgroundColor: AppColors.ink,
                  child: Icon(Icons.person, size: 36, color: AppColors.gold),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        displayName,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'نوع الحساب: $userRoleText',
                        style: const TextStyle(color: Colors.black54),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'المدينة: ${selectedCity ?? "غير محددة"}',
                        style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.edit_outlined, color: AppColors.ink),
                  onPressed: () {},
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 💳 KHAZANTI WALLET & LOYALTY CARD
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.ink,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.account_balance_wallet, color: AppColors.gold),
                        SizedBox(width: 8),
                        Text('محفظة خِزانتي ونقاط الولاء', style: TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold, fontSize: 16)),
                      ],
                    ),
                    Chip(
                      backgroundColor: AppColors.gold,
                      label: Text('${wallet.loyaltyPoints} نقطة ⭐', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppColors.ink)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('الرصيد المتاح للخصم', style: TextStyle(color: AppColors.cream, fontSize: 12)),
                        Text('${wallet.balanceNis.toInt()} ₪', style: const TextStyle(color: AppColors.gold, fontSize: 24, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.gold,
                        foregroundColor: AppColors.ink,
                      ),
                      onPressed: () => _showRedeemDialog(context, ref, wallet.loyaltyPoints),
                      child: const Text('استبدال النقاط خصماً'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Action Items List
          _MenuTile(
            icon: Icons.auto_awesome,
            title: 'مستشار الأناقة AI Stylist 🪄',
            subtitle: 'استشارة ذكية لتنسيق الملابس حسب المناسبات',
            onTap: () => context.push('/ai-stylist'),
          ),
          _MenuTile(
            icon: Icons.dry_cleaning_outlined,
            title: 'خِزانتي الرقمية - ملابسي التي أملكها 👔',
            subtitle: 'تنسيق ملابسك الشخصية مع القطع الجديدة في 3D',
            onTap: () => context.push('/digital-closet'),
          ),
          _MenuTile(
            icon: Icons.chat_bubble_outline,
            title: 'المحادثات المباشرة مع المحلات',
            subtitle: 'تواصل مباشر بخصوص المقاسات والشحنات',
            onTap: () => context.push('/chat'),
          ),
          _MenuTile(
            icon: Icons.local_shipping_outlined,
            title: 'طلباتي السابقة وحالة الشحنات',
            subtitle: 'متابعة الطلبات الجارية وتفاصيل الفواتير والـ PDF',
            onTap: () => context.push('/orders-history'),
          ),
          _MenuTile(
            icon: Icons.accessibility_new_outlined,
            title: 'قياساتي ومجسم 3D',
            subtitle: 'تعديل الطول، الوزن ومحيط الجسم',
            onTap: () => context.push('/virtual-fitting'),
          ),
          _MenuTile(
            icon: Icons.camera_front_outlined,
            title: 'مرآة الواقع المعزز AR Try-On',
            subtitle: 'تجربة القطع عبر كاميرا الهاتف المباشرة',
            onTap: () => context.push('/ar-mirror'),
          ),
          _MenuTile(
            icon: Icons.two_wheeler_outlined,
            title: 'تطبيق مندوب التوصيل Courier App',
            subtitle: 'استلام الشحنات وتوجيه الـ GPS والتسليم',
            onTap: () => context.push('/courier'),
          ),
          _MenuTile(
            icon: Icons.admin_panel_settings_outlined,
            title: 'لوحة إدارة النظام Super Admin',
            subtitle: 'توثيق المتاجر الجديدة وعمولات المنصة',
            onTap: () => context.push('/admin'),
          ),
          _MenuTile(
            icon: Icons.location_on_outlined,
            title: 'العناوين وأماكن التوصيل',
            subtitle: selectedCity ?? 'رام الله والبيرة',
            onTap: () => context.push('/city-select'),
          ),
          _MenuTile(
            icon: Icons.compare_arrows_outlined,
            title: 'مقارنة المنتجات',
            subtitle: 'مقارنة قطع الملابس بالأسعار والمحلات',
            onTap: () => context.push('/compare'),
          ),
          _MenuTile(
            icon: Icons.help_outline,
            title: 'مركز المساعدة والأسئلة الشائعة',
            subtitle: 'الدعم الفني وإجابات الاستفسارات',
            onTap: () => context.push('/help-center'),
          ),
          _MenuTile(
            icon: Icons.storefront_outlined,
            title: 'حساب التاجر ولوحة التحكم',
            subtitle: 'التبديل إلى لوحة إدارة المحل والمخزون',
            onTap: () => context.push('/merchant-dashboard'),
          ),

          const Divider(height: 32),

          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red,
              side: const BorderSide(color: Colors.red),
              minimumSize: const Size.fromHeight(50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            onPressed: () async {
              await ref.read(authControllerProvider.notifier).logout();
              ref.read(userAccountTypeProvider.notifier).state = 'visitor';
              if (context.mounted) {
                context.go('/account-type');
              }
            },
            icon: const Icon(Icons.logout),
            label: const Text('تسجيل الخروج'),
          ),
        ],
      ),
    );
  }

  void _showRedeemDialog(BuildContext context, WidgetRef ref, int currentPoints) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.cream,
        title: const Text('استبدال نقاط الولاء ⭐'),
        content: Text('لديك $currentPoints نقطة.\nكل 100 نقطة تساوي 10 ₪ رصيد خصم بمحفظتك!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.ink, foregroundColor: AppColors.gold),
            onPressed: () {
              ref.read(walletProvider.notifier).redeemPoints(100);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تم استبدال 100 نقطة بـ 10 ₪ رصيد بمحفظتك بنجاح!')),
              );
            },
            child: const Text('استبدال 100 نقطة'),
          ),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.stone,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        onTap: onTap,
        leading: CircleAvatar(
          backgroundColor: AppColors.cream,
          child: Icon(icon, color: AppColors.ink),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
      ),
    );
  }
}
