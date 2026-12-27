class ShopModel {
  final String id;
  final String name;
  final String logoUrl;
  final String city;
  final String address;
  final double rating;
  final int reviewsCount;
  final bool isVerified;
  final int followersCount;
  final List<String> categories;

  const ShopModel({
    required this.id,
    required this.name,
    required this.logoUrl,
    required this.city,
    required this.address,
    required this.rating,
    required this.reviewsCount,
    required this.isVerified,
    required this.followersCount,
    required this.categories,
  });

  ShopModel copyWith({
    String? id,
    String? name,
    String? logoUrl,
    String? city,
    String? address,
    double? rating,
    int? reviewsCount,
    bool? isVerified,
    int? followersCount,
    List<String>? categories,
  }) {
    return ShopModel(
      id: id ?? this.id,
      name: name ?? this.name,
      logoUrl: logoUrl ?? this.logoUrl,
      city: city ?? this.city,
      address: address ?? this.address,
      rating: rating ?? this.rating,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      isVerified: isVerified ?? this.isVerified,
      followersCount: followersCount ?? this.followersCount,
      categories: categories ?? this.categories,
    );
  }
}
