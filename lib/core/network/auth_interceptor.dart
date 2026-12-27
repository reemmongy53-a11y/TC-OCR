
/// lib/core/network/auth_interceptor.dart
import 'package:dio/dio.dart';

import 'token_storage.dart';

/// بيضيف التوكن على كل request، ولو انتهى بيجدده مرة واحدة.
/// QueuedInterceptor عشان كذا 401 مع بعض ما يعملوش كذا refresh.
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor({
    required this.storage,
    required this.plainDio,
    this.onSessionExpired,
  });

  final TokenStorage storage;

  /// Dio من غير interceptors عشان الـ refresh والإعادة ما يعلقوش في الطابور.
  final Dio plainDio;
  final void Function()? onSessionExpired;

  static const _publicPaths = [
    'auth/login/',
    'auth/register/',
    'auth/verify-email/',
    'auth/resend-code/',
    'auth/password-reset/',
    'auth/token/refresh/',
  ];

  bool _isPublic(String path) => _publicPaths.any(path.startsWith);

  @override
  Future<void> onRequest(
      RequestOptions options,
      RequestInterceptorHandler handler,
      ) async {
    if (!_isPublic(options.path)) {
      final token = await storage.access;
      if (token != null) options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
      DioException err,
      ErrorInterceptorHandler handler,
      ) async {
    final request = err.requestOptions;
    if (err.response?.statusCode != 401 || _isPublic(request.path)) {
      return handler.next(err);
    }

    try {
      var access = await storage.access;

      // لو request قبلنا جدد التوكن خلاص، نعيد على طول.
      if (access == null ||
          request.headers['Authorization'] == 'Bearer $access') {
        access = await _refresh();
      }
      if (access == null) {
        await _expire();
        return handler.next(err);
      }

      request.headers['Authorization'] = 'Bearer $access';
      final data = request.data;
      if (data is FormData) request.data = data.clone();

      handler.resolve(await plainDio.fetch<dynamic>(request));
    } on DioException catch (e) {
      // 401 هنا معناه الجلسة انتهت. مشكلة الشبكة ما تعملش logout.
      if (e.response?.statusCode == 401) await _expire();
      handler.next(e);
    }
  }

  Future<String?> _refresh() async {
    final refresh = await storage.refresh;
    if (refresh == null) return null;

    final response = await plainDio.post<Map<String, dynamic>>(
      'auth/token/refresh/',
      data: {'refresh': refresh},
    );
    final access = response.data!['access'] as String;
    await storage.save(
      access: access,
      refresh: response.data!['refresh'] as String? ?? refresh,
    );
    return access;
  }

  Future<void> _expire() async {
    await storage.clear();
    onSessionExpired?.call();
  }
}
