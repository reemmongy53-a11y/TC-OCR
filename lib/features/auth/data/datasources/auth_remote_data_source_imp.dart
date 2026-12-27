// lib/features/auth/data/datasources/auth_remote_data_source_imp.dart
import 'package:dio/dio.dart';

import '../../../../core/error/app_exception.dart';
import '../../../../core/localization/locale_keys.dart';
import '../../../../core/network/token_storage.dart';
import '../models/user_model.dart';
import 'auth_remote_data_source.dart';
import 'auth_session_data_source.dart';

class AuthRemoteDataSourceImpl
    implements AuthRemoteDataSource, AuthSessionDataSource {
  AuthRemoteDataSourceImpl({required this.dio, required this.tokens});

  final Dio dio;
  final TokenStorage tokens;

  @override
  Future<UserModel> login({
    required String username,
    required String password,
  }) =>
      _run(() async {
        final data = await _post('auth/login/', {
          'username': username,
          'password': password,
        });
        await _saveTokens(data);

        final me = await dio.get<Map<String, dynamic>>('auth/me/');
        return _user(me.data!);
      }, on401: LocaleKeys.errInvalidCredentials);

  @override
  Future<void> signUp({
    required String fullName,
    required String email,
    required String username,
    required String password,
  }) =>
      _run(() => _post('auth/register/', {
        'full_name': fullName,
        'email': email,
        'username': username,
        'password': password,
        // التطابق بيتأكد منه الـ form قبل ما نوصل هنا.
        'password_confirm': password,
      }));

  @override
  Future<UserModel> verifyEmailOtp({
    required String email,
    required String code,
  }) =>
      _run(() async {
        final data = await _post('auth/verify-email/', {
          'email': email,
          'code': code,
        });
        await _saveTokens(data);
        return _user(data['user'] as Map<String, dynamic>);
      }, on400: LocaleKeys.errInvalidCode);

  @override
  Future<void> resendOtp({required String email}) => _run(
          () => _post('auth/resend-code/', {'email': email, 'purpose': 'signup'}));

  @override
  Future<void> sendResetCode({required String email}) =>
      _run(() => _post('auth/password-reset/request/', {'email': email}));

  @override
  Future<String> verifyResetCode({
    required String email,
    required String code,
  }) =>
      _run(() async {
        final data = await _post('auth/password-reset/verify/', {
          'email': email,
          'code': code,
        });
        return data['reset_token'] as String;
      }, on400: LocaleKeys.errInvalidCode);

  @override
  Future<void> resetPassword({
    required String token,
    required String newPassword,
  }) =>
      _run(() => _post('auth/password-reset/confirm/', {
        'reset_token': token,
        'new_password': newPassword,
        'new_password_confirm': newPassword,
      }));

  @override
  Future<UserModel?> restore() async {
    try {
      if (await tokens.access == null) return null;

      final me = await dio.get<Map<String, dynamic>>('auth/me/');
      return _user(me.data!);
    } catch (_) {
      // لو الجلسة انتهت الـ interceptor بيمسح التوكن، ولو مفيش نت بيفضل.
      return null;
    }
  }

  @override
  Future<void> logout() async {
    try {
      final refresh = await tokens.refresh;
      if (refresh != null) await _post('auth/logout/', {'refresh': refresh});
    } on DioException {
      // حتى لو السيرفر مش متاح، لازم نخرج من الجهاز.
    } finally {
      await tokens.clear();
    }
  }

  Future<Map<String, dynamic>> _post(
      String path,
      Map<String, dynamic> body,
      ) async {
    final response = await dio.post<dynamic>(path, data: body);
    final data = response.data;
    // ردود زي logout (204) بتيجي فاضية.
    return data is Map<String, dynamic> ? data : {};
  }

  Future<void> _saveTokens(Map<String, dynamic> data) => tokens.save(
    access: data['access'] as String,
    refresh: data['refresh'] as String,
  );

  /// الـ id جاي int من السيرفر.
  UserModel _user(Map<String, dynamic> json) =>
      UserModel.fromJson({...json, 'id': '${json['id']}'});

  /// مؤقتاً بنعتمد على الـ status code لحد ما نعرف شكل جسم الخطأ.
  Future<T> _run<T>(
      Future<T> Function() action, {
        String? on400,
        String? on401,
      }) async {
    try {
      return await action();
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      final key = switch (status) {
        null => LocaleKeys.errNetwork,
        400 => on400,
        401 => on401,
        _ => null,
      };
      throw AppException(key ?? LocaleKeys.errUnknown);
    }
  }
}
