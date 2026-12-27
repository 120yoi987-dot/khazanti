import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_provider.dart';
import '../data/shops_repository.dart';
import '../domain/review_model.dart';
import '../domain/shop_model.dart';

final shopsRepositoryProvider = Provider<ShopsRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return ShopsRepository(apiClient);
});

final allShopsProvider = FutureProvider<List<ShopModel>>((ref) async {
  final repo = ref.watch(shopsRepositoryProvider);
  return repo.getAllShops();
});

final shopReviewsProvider =
    FutureProvider.family<List<ReviewModel>, String>((ref, shopName) async {
  final repo = ref.watch(shopsRepositoryProvider);
  return repo.getShopReviews(shopName);
});

class ShopFollowNotifier extends StateNotifier<Set<String>> {
  final ShopsRepository _repository;

  ShopFollowNotifier(this._repository) : super({});

  Future<void> toggleFollow(String shopId) async {
    final followed = await _repository.toggleFollowShop(shopId);
    if (followed) {
      state = {...state, shopId};
    } else {
      state = {...state}..remove(shopId);
    }
  }

  bool isFollowing(String shopId) => state.contains(shopId);
}

final shopFollowProvider =
    StateNotifierProvider<ShopFollowNotifier, Set<String>>((ref) {
  final repo = ref.watch(shopsRepositoryProvider);
  return ShopFollowNotifier(repo);
});
