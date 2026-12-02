/// Request body for user registration.
class RegisterRequest {
  final String fullName;
  final String email;
  final String phoneCode;
  final String phone;
  final String password;

  const RegisterRequest({
    required this.fullName,
    required this.email,
    required this.phoneCode,
    required this.phone,
    required this.password,
  });

  Map<String, dynamic> toJson() => {
    'fullName': fullName,
    'email': email,
    'phoneCode': phoneCode,
    'phone': phone,
    'password': password,
  };
}
