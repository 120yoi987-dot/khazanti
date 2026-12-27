import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_provider.dart';
import '../data/fitting_repository.dart';
import '../domain/avatar_profile.dart';
import '../domain/saved_profiles.dart';

final fittingRepositoryProvider = Provider<FittingRepository>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return FittingRepository(apiClient);
});

class SavedProfilesNotifier extends StateNotifier<List<SavedProfile>> {
  SavedProfilesNotifier()
      : super([
          const SavedProfile(
            id: 'prof_me',
            name: 'قياساتي الشخصية',
            profile: AvatarProfile(gender: 'رجالي', heightCm: 175, weightKg: 70),
          ),
          const SavedProfile(
            id: 'prof_brother',
            name: 'أخي محمد',
            profile: AvatarProfile(gender: 'رجالي', heightCm: 182, weightKg: 78),
          ),
          const SavedProfile(
            id: 'prof_sister',
            name: 'أختي سارة',
            profile: AvatarProfile(gender: 'نسائي', heightCm: 165, weightKg: 58),
          ),
        ]);

  void addProfile(String name, AvatarProfile profile) {
    final newProf = SavedProfile(
      id: 'prof_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      profile: profile,
    );
    state = [...state, newProf];
  }
}

final savedProfilesProvider =
    StateNotifierProvider<SavedProfilesNotifier, List<SavedProfile>>((ref) {
  return SavedProfilesNotifier();
});

class FittingAvatarNotifier extends StateNotifier<AvatarProfile> {
  final FittingRepository _repository;

  FittingAvatarNotifier(this._repository)
      : super(const AvatarProfile(gender: 'رجالي', heightCm: 175, weightKg: 70));

  void selectProfile(AvatarProfile profile) {
    state = profile;
  }

  Future<void> updateAvatar({
    String? gender,
    double? heightCm,
    double? weightKg,
    String? preferredFit,
  }) async {
    final updated = state.copyWith(
      gender: gender,
      heightCm: heightCm,
      weightKg: weightKg,
      preferredFit: preferredFit,
    );
    state = updated;
    await _repository.updateAvatarProfile(updated);
  }
}

final fittingAvatarProvider =
    StateNotifierProvider<FittingAvatarNotifier, AvatarProfile>((ref) {
  final repo = ref.watch(fittingRepositoryProvider);
  return FittingAvatarNotifier(repo);
});

final fitRecommendationProvider = Provider<FitRecommendation>((ref) {
  final avatar = ref.watch(fittingAvatarProvider);
  final repo = ref.watch(fittingRepositoryProvider);
  return repo.calculateRecommendation(avatar);
});
