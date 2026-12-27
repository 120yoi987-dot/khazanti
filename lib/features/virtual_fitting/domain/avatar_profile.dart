class AvatarProfile {
  final String gender; // رجالي | نسائي
  final double heightCm;
  final double weightKg;
  final String preferredFit; // ضيق | عادي | واسع

  const AvatarProfile({
    required this.gender,
    required this.heightCm,
    required this.weightKg,
    this.preferredFit = 'عادي',
  });

  AvatarProfile copyWith({
    String? gender,
    double? heightCm,
    double? weightKg,
    String? preferredFit,
  }) {
    return AvatarProfile(
      gender: gender ?? this.gender,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      preferredFit: preferredFit ?? this.preferredFit,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'gender': gender,
      'heightCm': heightCm,
      'weightKg': weightKg,
      'preferredFit': preferredFit,
    };
  }

  factory AvatarProfile.fromJson(Map<String, dynamic> json) {
    return AvatarProfile(
      gender: json['gender'] as String? ?? 'رجالي',
      heightCm: (json['heightCm'] as num?)?.toDouble() ?? 175.0,
      weightKg: (json['weightKg'] as num?)?.toDouble() ?? 70.0,
      preferredFit: json['preferredFit'] as String? ?? 'عادي',
    );
  }
}

class FitRecommendation {
  final String recommendedSize;
  final int matchPercentage;
  final String adviceNote;

  const FitRecommendation({
    required this.recommendedSize,
    required this.matchPercentage,
    required this.adviceNote,
  });
}
