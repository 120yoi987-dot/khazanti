import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_provider.dart';
import '../data/products_repository.dart';
import '../domain/product.dart';

final productsRepositoryProvider = Provider<ProductsRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return ProductsRepository(apiClient);
});

class ProductsNotifier extends StateNotifier<AsyncValue<List<Product>>> {
  final ProductsRepository _repository;
  String? _shopFilter;
  String? _searchQuery;

  ProductsNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadProducts();
  }

  Future<void> loadProducts() async {
    state = const AsyncValue.loading();
    try {
      final products = await _repository.getProducts(
        shop: _shopFilter,
        searchQuery: _searchQuery,
      );
      state = AsyncValue.data(products);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  void setFilter({String? shop, String? query}) {
    _shopFilter = shop;
    _searchQuery = query;
    loadProducts();
  }

  Future<bool> addProduct({
    required String name,
    required String shop,
    required double price,
    required bool pants,
    required String color,
    required String description,
    required List<String> sizes,
  }) async {
    try {
      await _repository.addProduct(
        name: name,
        shop: shop,
        price: price,
        pants: pants,
        color: color,
        description: description,
        sizes: sizes,
      );
      await loadProducts();
      return true;
    } catch (_) {
      return false;
    }
  }
}

final productsProvider =
    StateNotifierProvider<ProductsNotifier, AsyncValue<List<Product>>>((ref) {
  final repo = ref.watch(productsRepositoryProvider);
  return ProductsNotifier(repo);
});

// Cart & Favorites State
final bagProvider = StateProvider<Map<ProductVariant, int>>((ref) => {});

final favoritesProvider = StateProvider<Set<int>>((ref) => {});

final pickupOptionProvider = StateProvider<bool>((ref) => false);

final selectedCityProvider = StateProvider<String?>((ref) => 'رام الله والبيرة');

final userAccountTypeProvider = StateProvider<String>((ref) => 'visitor'); // visitor | customer | merchant

void adjustBag(WidgetRef ref, ProductVariant key, int delta) {
  final items = {...ref.read(bagProvider)};
  final current = items[key] ?? 0;
  final n = current + delta;
  if (n < 1) {
    items.remove(key);
  } else {
    items[key] = n;
  }
  ref.read(bagProvider.notifier).state = items;
}

void clearBag(WidgetRef ref) {
  ref.read(bagProvider.notifier).state = {};
}
