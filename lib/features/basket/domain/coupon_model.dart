class CouponModel {
  final String code;
  final double discountPercentage;
  final double maxDiscountAmount;
  final String description;

  const CouponModel({
    required this.code,
    required this.discountPercentage,
    required this.maxDiscountAmount,
    required this.description,
  });

  double calculateDiscount(double subtotal) {
    final discount = (subtotal * discountPercentage) / 100.0;
    return discount > maxDiscountAmount ? maxDiscountAmount : discount;
  }
}
