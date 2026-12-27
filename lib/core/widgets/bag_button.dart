import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_colors.dart';
import '../../features/market/providers/market_providers.dart';

class BagButton extends ConsumerWidget {
  const BagButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bag = ref.watch(bagProvider);
    final count = bag.values.fold(0, (a, b) => a + b);

    return IconButton(
      tooltip: 'السلة',
      onPressed: () => context.push('/bag'),
      icon: Badge.count(
        count: count,
        isLabelVisible: count > 0,
        backgroundColor: AppColors.ink,
        child: const Icon(Icons.shopping_bag_outlined),
      ),
    );
  }
}
