import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/product.dart';
import 'market_providers.dart';

class AiOutfitCombination {
  final Product top;
  final Product pants;
  final int matchScorePercentage;
  final String styleReasoning;

  const AiOutfitCombination({
    required this.top,
    required this.pants,
    required this.matchScorePercentage,
    required this.styleReasoning,
  });

  double get totalPrice => top.price + pants.price;
}

final aiOutfitMatcherProvider =
    Provider.family<AiOutfitCombination?, Product>((ref, selectedProduct) {
  final productsState = ref.watch(productsProvider);
  final allProducts = productsState.value ?? [];

  if (allProducts.isEmpty) return null;

  if (selectedProduct.pants) {
    // Look for matching top
    final tops = allProducts.where((p) => !p.pants).toList();
    if (tops.isEmpty) return null;

    final matchingTop = tops.firstWhere(
      (p) => p.color != selectedProduct.color,
      orElse: () => tops.first,
    );

    return AiOutfitCombination(
      top: matchingTop,
      pants: selectedProduct,
      matchScorePercentage: 97,
      styleReasoning:
          'تناسق ألوان خِزانتي الذكي: التناغم بين لون ${selectedProduct.color} للبنطلون ولون ${matchingTop.color} للقميص يمنحك مظهراً عصرية وأنيقة.',
    );
  } else {
    // Look for matching pants
    final pantsList = allProducts.where((p) => p.pants).toList();
    if (pantsList.isEmpty) return null;

    final matchingPants = pantsList.firstWhere(
      (p) => p.color != selectedProduct.color,
      orElse: () => pantsList.first,
    );

    return AiOutfitCombination(
      top: selectedProduct,
      pants: matchingPants,
      matchScorePercentage: 98,
      styleReasoning:
          'تناسق ألوان خِزانتي الذكي: درجة لون ${selectedProduct.color} تندمج بشكل جذاب مع بنطلون ${matchingPants.color} من متجر ${matchingPants.shop}.',
    );
  }
});
