import 'package:flutter/foundation.dart';
import 'package:scan_project/core/error/app_exception.dart';
import 'package:scan_project/core/localization/locale_keys.dart';
import 'package:scan_project/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:scan_project/features/auth/data/models/user_model.dart';

/// تنفيذ وهمي لحد ما الباك اند يتوصل. كود التحقق الصحيح: 123456
class FakeAuthRemoteDataSource implements AuthRemoteDataSource {
  static const String _validCode = '123456';

  Future<void> _wait() =>
      Future<void>.delayed(const Duration(milliseconds: 900));

  void _logCode(String email) {
    debugPrint('[FAKE AUTH] code sent to $email -> $_validCode');
  }

  void _checkCode(String code) {
    if (code != _validCode) {
      throw const AppException(LocaleKeys.errInvalidCode);
    }
  }

  @override
  Future<UserModel> login({
    required String username,
    required String password,
  }) async {
    await _wait();
    return UserModel(
      id: '1',
      fullName: 'Sara Mansour',
      email: 'sara.mansour@gmail.com',
      username: username,
      department: 'Accounting',
    );
  }

  @override
  Future<void> signUp({
    required String fullName,
    required String email,
    required String username,
    required String password,
  }) async {
    await _wait();
    _logCode(email);
  }

  @override
  Future<UserModel> verifyEmailOtp({
    required String email,
    required String code,
  }) async {
    await _wait();
    _checkCode(code);
    return UserModel(
      id: '1',
      fullName: 'Sara Mansour',
      email: email,
      username: 'sara.mansour',
      department: 'Accounting',
    );
  }

  @override
  Future<void> resendOtp({required String email}) async {
    await _wait();
    _logCode(email);
  }

  @override
  Future<void> sendResetCode({required String email}) async {
    await _wait();
    _logCode(email);
  }

  @override
  Future<String> verifyResetCode({
    required String email,
    required String code,
  }) async {
    await _wait();
    _checkCode(code);
    return 'fake-reset-token';
  }

  @override
  Future<void> resetPassword({
    required String token,
    required String newPassword,
  }) =>
      _wait();
}