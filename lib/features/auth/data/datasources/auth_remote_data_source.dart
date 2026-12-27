import 'package:scan_project/features/auth/data/models/user_model.dart';

/// ده العقد اللي الباك اند هيتربط بيه.
/// لما الـ API يجهز: اعملي كلاس implements AuthRemoteDataSource (Dio/http).
abstract class AuthRemoteDataSource {
  Future<UserModel> login({
    required String username,
    required String password,
  });

  Future<void> signUp({
    required String fullName,
    required String email,
    required String username,
    required String password,
  });

  Future<UserModel> verifyEmailOtp({
    required String email,
    required String code,
  });

  Future<void> resendOtp({required String email});

  Future<void> sendResetCode({required String email});

  Future<String> verifyResetCode({
    required String email,
    required String code,
  });

  Future<void> resetPassword({
    required String token,
    required String newPassword,
  });
}
