enum UserRole { visitor, customer, merchant }

class UserModel {
  final String id;
  final String name;
  final String phone;
  final UserRole role;
  final String? storeName;
  final String? city;
  final String token;

  const UserModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.role,
    this.storeName,
    this.city,
    required this.token,
  });

  UserModel copyWith({
    String? id,
    String? name,
    String? phone,
    UserRole? role,
    String? storeName,
    String? city,
    String? token,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      storeName: storeName ?? this.storeName,
      city: city ?? this.city,
      token: token ?? this.token,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'role': role.name,
      'storeName': storeName,
      'city': city,
      'token': token,
    };
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      name: json['name'] as String,
      phone: json['phone'] as String,
      role: UserRole.values.firstWhere(
        (e) => e.name == json['role'],
        orElse: () => UserRole.customer,
      ),
      storeName: json['storeName'] as String?,
      city: json['city'] as String?,
      token: json['token'] as String,
    );
  }
}
