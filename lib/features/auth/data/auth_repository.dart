import 'dart:async';
import '../../../core/network/api_client.dart';
import '../domain/user_model.dart';

class AuthRepository {
  final ApiClient _apiClient;

  AuthRepository(this._apiClient);

  Future<bool> sendOtp(String phone) async {
    if (phone.isEmpty || phone.length < 9) {
      throw ApiException('يرجى إدخال رقم هاتف صحيح');
    }
    await _apiClient.post('/auth/send-otp', {'phone': phone});
    return true;
  }

  Future<UserModel> verifyOtp(String phone, String code) async {
    if (code.length != 4) {
      throw ApiException('رمز التأكيد يجب أن يتكون من 4 أرقام');
    }

    // Simulated API authentication call
    await _apiClient.post('/auth/verify-otp', {'phone': phone, 'code': code});

    final user = UserModel(
      id: 'cust_${DateTime.now().millisecondsSinceEpoch}',
      name: 'مستخدم خِزانتي',
      phone: phone,
      role: UserRole.customer,
      city: 'رام الله والبيرة',
      token: 'jwt_token_${DateTime.now().millisecondsSinceEpoch}',
    );

    _apiClient.setAuthToken(user.token);
    return user;
  }

  Future<UserModel> registerMerchant({
    required String storeName,
    required String ownerName,
    required String phone,
    required String city,
  }) async {
    if (storeName.isEmpty || ownerName.isEmpty || phone.isEmpty) {
      throw ApiException('جميع الحقول المطلوبة يجب تعبئتها');
    }

    await _apiClient.post('/auth/register-merchant', {
      'storeName': storeName,
      'ownerName': ownerName,
      'phone': phone,
      'city': city,
    });

    final user = UserModel(
      id: 'merch_${DateTime.now().millisecondsSinceEpoch}',
      name: ownerName,
      phone: phone,
      role: UserRole.merchant,
      storeName: storeName,
      city: city,
      token: 'jwt_merchant_token_${DateTime.now().millisecondsSinceEpoch}',
    );

    _apiClient.setAuthToken(user.token);
    return user;
  }

  Future<void> logout() async {
    await _apiClient.post('/auth/logout', {});
    _apiClient.setAuthToken(null);
  }
}
