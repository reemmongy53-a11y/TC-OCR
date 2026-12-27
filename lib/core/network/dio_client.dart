/// lib/core/network/dio_client.dart
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../config/app_config.dart';
import 'auth_interceptor.dart';
import 'token_storage.dart';

class DioClient {
  DioClient._();

  static const TokenStorage tokens = TokenStorage();

  /// main() بيحط هنا الرجوع لشاشة Login.
  static void Function()? onSessionExpired;

  static final Dio dio = _create();

  static Dio _create() {
    final dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 30),
        headers: {'Accept': 'application/json'},
      ),
    );

    dio.interceptors.add(
      AuthInterceptor(
        storage: tokens,
        plainDio: Dio(dio.options),
        onSessionExpired: () => onSessionExpired?.call(),
      ),
    );

    if (kDebugMode) {
      // من غير headers ولا bodies عشان الباسورد والتوكن ما يتطبعوش.
      dio.interceptors.add(
        LogInterceptor(
          requestHeader: false,
          responseHeader: false,
          logPrint: (line) => debugPrint(line.toString()),
        ),
      );
    }

    return dio;
  }
}
