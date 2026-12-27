import 'package:scan_project/core/error/app_exception.dart';
import 'package:scan_project/core/localization/locale_keys.dart';
import 'package:scan_project/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:scan_project/features/auth/data/datasources/auth_session_data_source.dart';
import 'package:scan_project/features/auth/domain/entities/user_entity.dart';
import 'package:scan_project/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._remote, {AuthSessionDataSource? session})
      : _session = session;

  final AuthRemoteDataSource _remote;

  /// null مع الـ Fake.
  final AuthSessionDataSource? _session;

  UserEntity? _currentUser;

  @override
  UserEntity? get currentUser => _currentUser;

  /// بتتنادى مرة واحدة من main() قبل runApp.
  Future<void> restoreSession() async {
    _currentUser = await _session?.restore();
  }

  /// أي خطأ مش متوقع بيتحول لـ AppException عشان الـ Cubits تتعامل مع نوع واحد
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on AppException {
      rethrow;
    } catch (_) {
      throw const AppException(LocaleKeys.errUnknown);
    }
  }

  @override
  Future<UserEntity> login({
    required String username,
    required String password,
  }) =>
      _guard(() async {
        final user =
        await _remote.login(username: username, password: password);
        _currentUser = user;
        return user;
      });

  @override
  Future<void> signUp({
    required String fullName,
    required String email,
    required String username,
    required String password,
  }) =>
      _guard(
            () => _remote.signUp(
          fullName: fullName,
          email: email,
          username: username,
          password: password,
        ),
      );

  @override
  Future<UserEntity> verifyEmailOtp({
    required String email,
    required String code,
  }) =>
      _guard(() async {
        final user = await _remote.verifyEmailOtp(email: email, code: code);
        _currentUser = user;
        return user;
      });

  @override
  Future<void> resendOtp({required String email}) =>
      _guard(() => _remote.resendOtp(email: email));

  @override
  Future<void> sendResetCode({required String email}) =>
      _guard(() => _remote.sendResetCode(email: email));

  @override
  Future<String> verifyResetCode({
    required String email,
    required String code,
  }) =>
      _guard(() => _remote.verifyResetCode(email: email, code: code));

  @override
  Future<void> resetPassword({
    required String token,
    required String newPassword,
  }) =>
      _guard(
            () => _remote.resetPassword(token: token, newPassword: newPassword),
      );

  @override
  Future<void> logout() => _guard(() async {
    await _session?.logout();
    _currentUser = null;
  });
}
