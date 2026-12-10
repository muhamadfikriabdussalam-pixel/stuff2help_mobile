import 'package:dio/dio.dart';
import '../constants/api_constants.dart';
import 'auth_interceptor.dart';

class DioClient {
  static final Dio dio = Dio(
    BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 60), // ← ubah jadi 60 detik
      receiveTimeout: const Duration(seconds: 60), // ← ubah jadi 60 detik
      headers: {'Accept': 'application/json'},
    ),
  )..interceptors.add(AuthInterceptor());
}
