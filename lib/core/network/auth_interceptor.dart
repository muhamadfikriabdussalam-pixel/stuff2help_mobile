import 'package:dio/dio.dart';

import '../storage/secure_storage.dart';

class AuthInterceptor extends Interceptor {
  static void Function()? onUnauthorized;

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await SecureStorage.getToken();

    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final statusCode = err.response?.statusCode;
    final path = err.requestOptions.path;
    final isAuthEndpoint =
        path.endsWith('/login') ||
        path.endsWith('/register') ||
        path.endsWith('/auth/google-sync');

    if (statusCode == 401 && !isAuthEndpoint) {
      await SecureStorage.deleteToken();
      onUnauthorized?.call();
    }

    handler.next(err);
  }
}
