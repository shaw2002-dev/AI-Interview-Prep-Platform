class UserModel {
  final String fullName;
  final String email;

  const UserModel({
    required this.fullName,
    required this.email,
  });

  factory UserModel.fromJson(
      Map<String, dynamic> json,
      ) {
    return UserModel(
      fullName:
      json['full_name'] as String,
      email:
      json['email'] as String,
    );
  }
}