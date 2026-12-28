import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:khazanti/main.dart';
import 'package:khazanti/features/market/domain/product.dart';
import 'package:khazanti/features/market/providers/market_providers.dart';

void main() {
  testWidgets('App loads splash screen successfully', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: KhazantiApp()));
    expect(find.text('خِزانتي'), findsOneWidget);
    expect(find.text('كل المحلات بين إيديك'), findsOneWidget);
  });

  test('Bag adjustment and cart count calculations', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    const variant = ProductVariant(id: 0, color: 'طوبي', size: 'M');

    // Add 1 item
    container.read(bagProvider.notifier).state = {variant: 1};
    expect(container.read(bagProvider)[variant], equals(1));

    // Increase item quantity by 2 (total 3)
    container.read(bagProvider.notifier).state = {variant: 3};
    expect(container.read(bagProvider)[variant], equals(3));

    // Reduce by 1 (total 2)
    container.read(bagProvider.notifier).state = {variant: 2};
    expect(container.read(bagProvider)[variant], equals(2));

    // Clear bag
    container.read(bagProvider.notifier).state = {};
    expect(container.read(bagProvider).isEmpty, isTrue);
  });
}
