import 'package:dio/dio.dart'; // ✅ Tambahkan import ini
import '../../../models/user_model.dart';
import 'auth_service.dart';

class AuthRepository {
  final AuthService service;

  AuthRepository(this.service);

  Future<Map<String, dynamic>> login(
    String usernameOrEmail,
    String password,
  ) async {
    final response = await service.login(usernameOrEmail, password);
    return response.data;
  }

  Future<void> register(Map<String, dynamic> data) async {
    await service.register(data);
  }

  Future<UserModel> profile() async {
    final response = await service.profile();
    return UserModel.fromJson(response.data['data']);
  }

  Future<void> logout() async {
    await service.logout();
  }

  Future<UserModel> updateProfile(FormData formData) async {
    final response = await service.updateProfile(formData);
    return UserModel.fromJson(response.data['data']);
  }
}
