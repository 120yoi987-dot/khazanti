import '../../../core/network/api_client.dart';
import '../domain/avatar_profile.dart';

class FittingRepository {
  final ApiClient _apiClient;
  AvatarProfile _currentAvatar = const AvatarProfile(
    gender: 'رجالي',
    heightCm: 175.0,
    weightKg: 70.0,
  );

  FittingRepository(this._apiClient);

  Future<AvatarProfile> getAvatarProfile() async {
    await _apiClient.get('/user/fitting-avatar');
    return _currentAvatar;
  }

  Future<AvatarProfile> updateAvatarProfile(AvatarProfile profile) async {
    await _apiClient.put('/user/fitting-avatar', profile.toJson());
    _currentAvatar = profile;
    return _currentAvatar;
  }

  /// Calculates size recommendation based on BMI and height/weight dynamics
  FitRecommendation calculateRecommendation(AvatarProfile avatar) {
    final bmi = avatar.weightKg / ((avatar.heightCm / 100) * (avatar.heightCm / 100));

    String size;
    int match;
    String advice;

    if (bmi < 18.5) {
      size = 'S';
      match = 94;
      advice = 'مقاس S يعطيك إطلالة متناسقة وأنيقة كونه يتناسب مع البنية النحيفة.';
    } else if (bmi < 24.9) {
      if (avatar.heightCm > 180) {
        size = 'L';
        match = 96;
        advice = 'مقاس L يضمن لك طول الكم والظهر المناسب لقياساتك.';
      } else {
        size = 'M';
        match = 98;
        advice = 'المقاس القياسي M يطابق بنية جسدك تماماً بنسبة ممتازة.';
      }
    } else if (bmi < 29.9) {
      size = 'L';
      match = 92;
      advice = 'مقاس L يمنحك راحة وسلاسة في الحركة خلال يومك.';
    } else {
      size = 'XL';
      match = 90;
      advice = 'مقاس XL يضمن لك قصّة واسعة ومريحة جداً.';
    }

    return FitRecommendation(
      recommendedSize: size,
      matchPercentage: match,
      adviceNote: advice,
    );
  }
}
