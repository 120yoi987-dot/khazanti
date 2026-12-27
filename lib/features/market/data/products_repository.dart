import '../../../core/network/api_client.dart';
import '../domain/product.dart';
import 'mock_products.dart';

class ProductsRepository {
  final ApiClient _apiClient;
  final List<Product> _productsInMemory = List.from(mockProducts);

  ProductsRepository(this._apiClient);

  Future<List<Product>> getProducts({
    String? shop,
    String? searchQuery,
    String? city,
  }) async {
    await _apiClient.get('/products');

    List<Product> results = List.from(_productsInMemory);

    if (shop != null && shop.isNotEmpty) {
      results = results.where((p) => p.shop == shop).toList();
    }

    if (searchQuery != null && searchQuery.isNotEmpty) {
      final cleanQuery = searchQuery.replaceAll(RegExp(r'[ً-ْ]'), '').toLowerCase();
      results = results.where((p) {
        final cleanName = p.name.replaceAll(RegExp(r'[ً-ْ]'), '').toLowerCase();
        final cleanShop = p.shop.replaceAll(RegExp(r'[ً-ْ]'), '').toLowerCase();
        return cleanName.contains(cleanQuery) || cleanShop.contains(cleanQuery);
      }).toList();
    }

    return results;
  }

  Future<Product?> getProductById(int id) async {
    await _apiClient.get('/products/$id');
    try {
      return _productsInMemory.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<List<String>> getShops() async {
    await _apiClient.get('/shops');
    return _productsInMemory.map((p) => p.shop).toSet().toList();
  }

  Future<Product> addProduct({
    required String name,
    required String shop,
    required double price,
    required bool pants,
    required String color,
    required String description,
    required List<String> sizes,
  }) async {
    final response = await _apiClient.post('/products', {
      'name': name,
      'shop': shop,
      'price': price,
      'pants': pants,
      'color': color,
      'description': description,
      'sizes': sizes,
    });

    final newProduct = Product(
      id: _productsInMemory.length,
      shop: shop,
      name: name,
      price: price,
      pants: pants,
      color: color,
      description: description,
      availableSizes: sizes,
    );

    _productsInMemory.add(newProduct);
    return newProduct;
  }
}
