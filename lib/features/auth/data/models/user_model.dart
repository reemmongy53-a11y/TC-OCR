import 'package:scan_project/features/auth/domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.fullName,
    required super.email,
    required super.username,
    super.department,
  });

  // TODO(backend): عدّلي أسماء الـ keys حسب الـ response الحقيقي
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'].toString(),
      fullName: json['full_name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      username: json['username'] as String? ?? '',
      department: json['department'] as String?,
    );
  }
}