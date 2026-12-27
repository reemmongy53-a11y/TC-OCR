/// lib/features/auth/data/datasources/auth_session_data_source.dart
import '../models/user_model.dart';

/// عمليات الجلسة المحفوظة، ومحتاجها التنفيذ الحقيقي بس.
abstract class AuthSessionDataSource {
  /// المستخدم صاحب التوكن المحفوظ، أو null لو مفيش جلسة.
  Future<UserModel?> restore();

  Future<void> logout();
}
