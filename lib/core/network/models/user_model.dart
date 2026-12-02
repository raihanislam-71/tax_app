/// User model returned from login / register / verify-email.
class UserModel {
  final String id;
  final String fullName;
  final String email;
  final String? phoneCode;
  final String? phone;
  final String? avatar;
  final String role;
  final bool emailVerified;

  const UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    this.phoneCode,
    this.phone,
    this.avatar,
    this.role = 'user',
    this.emailVerified = false,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String? ?? json['_id'] as String? ?? '',
      fullName: json['fullName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phoneCode: json['phoneCode'] as String?,
      phone: json['phone'] as String?,
      avatar: json['avatar'] as String?,
      role: json['role'] as String? ?? 'user',
      emailVerified: json['emailVerified'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'fullName': fullName,
    'email': email,
    'phoneCode': phoneCode,
    'phone': phone,
    'avatar': avatar,
    'role': role,
    'emailVerified': emailVerified,
  };
}
