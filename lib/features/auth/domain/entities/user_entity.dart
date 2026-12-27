class UserEntity {
  final String id;
  final String fullName;
  final String email;
  final String username;

  /// اسم القسم (جاي من الباك اند، مش بيتترجم)
  final String? department;

  const UserEntity({
    required this.id,
    required this.fullName,
    required this.email,
    required this.username,
    this.department,
  });
}