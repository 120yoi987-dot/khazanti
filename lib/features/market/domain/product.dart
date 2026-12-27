class Product {
  final int id;
  final String shop;
  final String name;
  final double price;
  final bool pants;
  final String color;
  final String description;
  final List<String> availableSizes;

  const Product({
    required this.id,
    required this.shop,
    required this.name,
    required this.price,
    required this.pants,
    required this.color,
    this.description = 'قطعة ملابس أنيقة وعصرية تناسب مختلف الأذواق والمناسبات.',
    this.availableSizes = const ['S', 'M', 'L', 'XL'],
  });
}

class ProductVariant {
  final int id;
  final String color;
  final String size;

  const ProductVariant({
    required this.id,
    required this.color,
    required this.size,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProductVariant &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          color == other.color &&
          size == other.size;

  @override
  int get hashCode => Object.hash(id, color, size);
}
