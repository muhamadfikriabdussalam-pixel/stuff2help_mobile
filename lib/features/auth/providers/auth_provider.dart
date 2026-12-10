import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';

import '../../../core/network/auth_interceptor.dart';
import '../../../core/storage/secure_storage.dart';
import '../../../models/user_model.dart';
import '../data/auth_repository.dart';
import '../data/auth_service.dart';

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final notifier = AuthNotifier(AuthRepository(AuthService()));
  AuthInterceptor.onUnauthorized = notifier.clearSession;
  return notifier;
});

class AuthState {
  final UserModel? user;
  final bool isLoading;

  const AuthState({this.user, this.isLoading = false});

  AuthState copyWith({UserModel? user, bool? isLoading}) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  bool get isAuthenticated => user != null;
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository repository;

  AuthNotifier(this.repository) : super(const AuthState());

  Future<void> loadUser() async {
    try {
      final token = await SecureStorage.getToken();
      if (token == null) {
        state = const AuthState();
        return;
      }
      state = state.copyWith(isLoading: true);
      final user = await repository.profile();
      state = state.copyWith(user: user, isLoading: false);
    } catch (_) {
      await SecureStorage.deleteToken();
      state = const AuthState();
    }
  }

  Future<void> refreshProfile() async {
    try {
      final token = await SecureStorage.getToken();
      if (token == null) return;
      final user = await repository.profile();
      state = state.copyWith(user: user);
    } catch (_) {
      // keep state
    }
  }

  Future<void> login(String usernameOrEmail, String password) async {
    state = state.copyWith(isLoading: true);
    try {
      final response = await repository.login(usernameOrEmail, password);
      final token = response['access_token'];
      await SecureStorage.saveToken(token);
      final userData = response['user'];
      UserModel user = UserModel.fromJson(userData);
      state = state.copyWith(user: user, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false);
      rethrow;
    }
  }

  Future<void> register(Map<String, dynamic> data) async {
    state = state.copyWith(isLoading: true);
    try {
      await repository.register(data);
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false);
      rethrow;
    }
  }

  Future<void> logout() async {
    try {
      await repository.logout();
    } catch (_) {}
    await SecureStorage.deleteToken();
    state = const AuthState();
  }

  // Update profile (upload foto)
  Future<void> updateProfile(FormData formData) async {
    state = state.copyWith(isLoading: true);
    try {
      final updatedUser = await repository.updateProfile(formData);
      state = state.copyWith(user: updatedUser, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false);
      rethrow;
    }
  }

  // ✅ Method baru untuk update user dari luar (misal Google Sign-In)
  void updateUser(UserModel? user) {
    state = AuthState(user: user, isLoading: false);
  }

  void clearSession() {
    state = const AuthState();
  }

  // ✅ Method baru untuk mengatur loading dari luar
  void setLoading(bool loading) {
    state = state.copyWith(isLoading: loading);
  }
}
