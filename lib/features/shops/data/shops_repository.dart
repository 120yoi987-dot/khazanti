import '../../../core/network/api_client.dart';
import '../domain/review_model.dart';
import '../domain/shop_model.dart';

class ShopsRepository {
  final ApiClient _apiClient;

  final List<ShopModel> _mockShops = [
    const ShopModel(
      id: 'shop_1',
      name: 'نَسج',
      logoUrl: '',
      city: 'رام الله والبيرة',
      address: 'شارع الإرسال، عمارة الأمل',
      rating: 4.9,
      reviewsCount: 128,
      isVerified: true,
      followersCount: 1420,
      categories: ['قمصان', 'كتّان', 'رسمي'],
    ),
    const ShopModel(
      id: 'shop_2',
      name: 'مدى',
      logoUrl: '',
      city: 'نابلس',
      address: 'شارع رفيديا الرئيسي',
      rating: 4.7,
      reviewsCount: 95,
      isVerified: true,
      followersCount: 980,
      categories: ['بنطلونات', 'كاجوال'],
    ),
    const ShopModel(
      id: 'shop_3',
      name: 'خيط',
      logoUrl: '',
      city: 'القدس',
      address: 'شارع صلاح الدين',
      rating: 4.8,
      reviewsCount: 64,
      isVerified: false,
      followersCount: 510,
      categories: ['قطنيات', 'صيفي'],
    ),
  ];

  final Map<String, List<ReviewModel>> _mockReviews = {
    'نَسج': [
      ReviewModel(
        id: 'rev_1',
        userName: 'خالد عبد الله',
        rating: 5.0,
        comment: 'خامة القماش ممتازة والتوصيل كان أسرع مما توقعت!',
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
      ReviewModel(
        id: 'rev_2',
        userName: 'منار علي',
        rating: 4.8,
        comment: 'المقاس دقيق جداً ومتطابق مع القياس الافتراضي 3D.',
        createdAt: DateTime.now().subtract(const Duration(days: 5)),
      ),
    ],
  };

  final Set<String> _followedShops = {};

  ShopsRepository(this._apiClient);

  Future<List<ShopModel>> getAllShops() async {
    await _apiClient.get('/shops');
    return List.unmodifiable(_mockShops);
  }

  Future<ShopModel?> getShopByName(String name) async {
    await _apiClient.get('/shops/search?name=$name');
    try {
      return _mockShops.firstWhere((s) => s.name == name);
    } catch (_) {
      return null;
    }
  }

  Future<List<ReviewModel>> getShopReviews(String shopName) async {
    await _apiClient.get('/shops/$shopName/reviews');
    return _mockReviews[shopName] ?? [];
  }

  Future<bool> toggleFollowShop(String shopId) async {
    await _apiClient.post('/shops/$shopId/toggle-follow', {});
    if (_followedShops.contains(shopId)) {
      _followedShops.remove(shopId);
      return false;
    } else {
      _followedShops.add(shopId);
      return true;
    }
  }

  bool isFollowingShop(String shopId) => _followedShops.contains(shopId);

  Future<ReviewModel> addReview({
    required String shopName,
    required double rating,
    required String comment,
  }) async {
    await _apiClient.post('/shops/$shopName/reviews', {
      'rating': rating,
      'comment': comment,
    });

    final newReview = ReviewModel(
      id: 'rev_${DateTime.now().millisecondsSinceEpoch}',
      userName: 'مستخدم خِزانتي',
      rating: rating,
      comment: comment,
      createdAt: DateTime.now(),
    );

    if (!_mockReviews.containsKey(shopName)) {
      _mockReviews[shopName] = [];
    }
    _mockReviews[shopName]!.insert(0, newReview);
    return newReview;
  }
}
