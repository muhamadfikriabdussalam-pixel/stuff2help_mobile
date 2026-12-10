import 'package:dio/dio.dart';
import '../../../core/network/dio_client.dart';

class AuthService {
  Future<Response> login(String usernameOrEmail, String password) {
    return DioClient.dio.post(
      '/login',
      data: {'username_or_email': usernameOrEmail, 'password': password},
    );
  }

  Future<Response> register(Map<String, dynamic> data) {
    return DioClient.dio.post('/register', data: data);
  }

  Future<Response> profile() {
    return DioClient.dio.get('/profile');
  }

  Future<Response> logout() {
    return DioClient.dio.post('/logout');
  }

  // ✅ Tambahkan method update profile (support upload file)
  Future<Response> updateProfile(FormData formData) {
    return DioClient.dio.post(
      '/profile/update',
      data: formData,
      options: Options(headers: {'Content-Type': 'multipart/form-data'}),
    );
  }
}
