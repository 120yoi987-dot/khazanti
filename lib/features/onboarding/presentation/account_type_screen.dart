import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../market/providers/market_providers.dart';

class AccountTypeScreen extends ConsumerWidget {
  const AccountTypeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.ink,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              Image.asset('assets/icon.png', height: 110),
              const SizedBox(height: 16),
              const Text(
                'مرحباً بك في خِزانتي',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: AppColors.gold,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'اختر نوع الحساب للمتابعة',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.cream, fontSize: 16),
              ),
              const Spacer(),
              _AccountCard(
                title: 'تسوق كزبون',
                subtitle: 'استكشف المحلات، نسّق قطعك في 3D واشترِ بسهولة',
                icon: Icons.person_outline,
                onTap: () {
                  ref.read(userAccountTypeProvider.notifier).state = 'customer';
                  context.push('/city-select');
                },
              ),
              const SizedBox(height: 16),
              _AccountCard(
                title: 'انضم كتاجر / محل',
                subtitle: 'اعرض منتجاتك، درّ أرباحك، ووصل لآلاف الزبائن',
                icon: Icons.storefront_outlined,
                onTap: () {
                  ref.read(userAccountTypeProvider.notifier).state = 'merchant';
                  context.push('/merchant-auth');
                },
              ),
              const SizedBox(height: 24),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.gold,
                  side: const BorderSide(color: AppColors.gold, width: 1.5),
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: () {
                  ref.read(userAccountTypeProvider.notifier).state = 'visitor';
                  context.go('/city-select');
                },
                child: const Text(
                  'التصفّح كزائر',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _AccountCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.stone,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: AppColors.ink,
                child: Icon(icon, color: AppColors.gold, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.ink),
            ],
          ),
        ),
      ),
    );
  }
}
