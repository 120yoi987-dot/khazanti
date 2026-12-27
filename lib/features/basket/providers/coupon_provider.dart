import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/coupon_model.dart';

final availableCoupons = <String, CouponModel>{
  'KHAZANTI20': const CouponModel(
    code: 'KHAZANTI20',
    discountPercentage: 20.0,
    maxDiscountAmount: 40.0,
    description: 'خصم 20% بمناسبة إطلاق المنصة',
  ),
  'RAMALLAH15': const CouponModel(
    code: 'RAMALLAH15',
    discountPercentage: 15.0,
    maxDiscountAmount: 30.0,
    description: 'خصم 15% على شحنات مدينة رام الله والبيرة',
  ),
};

class AppliedCouponNotifier extends StateNotifier<CouponModel?> {
  AppliedCouponNotifier() : super(null);

  bool applyCoupon(String code) {
    final cleanCode = code.trim().toUpperCase();
    if (availableCoupons.containsKey(cleanCode)) {
      state = availableCoupons[cleanCode];
      return true;
    }
    return false;
  }

  void removeCoupon() {
    state = null;
  }
}

final appliedCouponProvider =
    StateNotifierProvider<AppliedCouponNotifier, CouponModel?>((ref) {
  return AppliedCouponNotifier();
});
