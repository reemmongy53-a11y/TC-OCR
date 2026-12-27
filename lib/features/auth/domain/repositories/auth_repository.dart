import 'package:scan_project/features/auth/domain/entities/user_entity.dart';

/// كل الأخطاء المتوقعة بتتحول لـ AppException (core/error).
abstract class AuthRepository {
  /// المستخدم الحالي بعد تسجيل الدخول (null لو مفيش session)
  UserEntity? get currentUser;

  Future<UserEntity> login({
    required String username,
    required String password,
  });

  /// بيعمل الحساب وبيبعت كود تأكيد على الإيميل
  Future<void> signUp({
    required String fullName,
    required String email,
    required String username,
    required String password,
  });

  Future<UserEntity> verifyEmailOtp({
    required String email,
    required String code,
  });

  Future<void> resendOtp({required String email});

  Future<void> sendResetCode({required String email});

  /// بيرجّع توكن مؤقت بيتبعت مع resetPassword
  Future<String> verifyResetCode({
    required String email,
    required String code,
  });

  Future<void> resetPassword({
    required String token,
    required String newPassword,
  });

  Future<void> logout();
}