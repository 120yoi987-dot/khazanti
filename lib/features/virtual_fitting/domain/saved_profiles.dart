import 'avatar_profile.dart';

class SavedProfile {
  final String id;
  final String name; // مثال: قياساتي الشخصية، أخي محمد، صديقي
  final AvatarProfile profile;

  const SavedProfile({
    required this.id,
    required this.name,
    required this.profile,
  });
}
