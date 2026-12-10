import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;

import '../../../core/config/google_config.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/storage/secure_storage.dart';
import '../../../models/user_model.dart';
import 'auth_provider.dart';

class GoogleSyncResult {
  final UserModel user;
  final bool isNewUser;

  const GoogleSyncResult({required this.user, required this.isNewUser});
}

final googleAuthProvider = Provider<GoogleAuthNotifier>((ref) {
  return GoogleAuthNotifier(ref);
});

class GoogleAuthNotifier {
  final Ref _ref;
  GoogleAuthNotifier(this._ref);

  GoogleSignIn? _googleSignIn;

  GoogleSignIn get _getGoogleSignIn {
    _googleSignIn ??= GoogleSignIn(
      clientId: defaultTargetPlatform == TargetPlatform.iOS
          ? GoogleConfig.iosClientId
          : null,
      serverClientId: GoogleConfig.webClientId,
      scopes: ['email', 'profile'],
    );
    return _googleSignIn!;
  }

  Future<GoogleSyncResult?> signInWithGoogle() async {
    if (kIsWeb) {
      return await _signInWithGoogleWeb();
    } else {
      return await _signInWithGoogleMobile();
    }
  }

  Future<GoogleSyncResult?> _signInWithGoogleMobile() async {
    try {
      final googleUser = await _getGoogleSignIn.signIn();
      if (googleUser == null) return null;
      final googleAuth = await googleUser.authentication;
      final accessToken = googleAuth.accessToken;
      final idToken = googleAuth.idToken;
      if (accessToken == null || idToken == null) {
        throw Exception('Token Google tidak valid (idToken null)');
      }

      final supabase = Supabase.instance.client;
      final response = await supabase.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
        accessToken: accessToken,
      );
      final session = response.session;
      if (session == null) {
        throw Exception('Session Supabase tidak ditemukan');
      }

      return await syncSessionToLaravel(session, idToken: idToken);
    } catch (e) {
      throw Exception('Gagal login dengan Google: $e');
    }
  }

  Future<GoogleSyncResult?> _signInWithGoogleWeb() async {
    try {
      final supabase = Supabase.instance.client;
      final existingSession = supabase.auth.currentSession;
      if (existingSession != null) {
        return await syncSessionToLaravel(existingSession);
      }

      await supabase.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: Uri.base.origin,
      );
      return null;
    } catch (e) {
      throw Exception('Gagal login dengan Google (web): $e');
    }
  }

  /// Sync active Supabase/Google session with Laravel API and save Sanctum token.
  Future<GoogleSyncResult> syncSessionToLaravel(
    Session session, {
    String? idToken,
    String? role,
  }) async {
    final userData = session.user;
    final nama =
        userData.userMetadata?['full_name'] ??
        userData.userMetadata?['name'] ??
        userData.email?.split('@').first ??
        'User';
    final foto =
        userData.userMetadata?['avatar_url'] ?? userData.userMetadata?['picture'];

    final payload = <String, dynamic>{
      'access_token': session.accessToken,
      'id_token': ?idToken,
      'role': ?role,
      'nama': nama,
      'foto_profil': ?foto,
    };

    final response = await DioClient.dio.post('/auth/google-sync', data: payload);
    final data = response.data as Map<String, dynamic>;

    final token = (data['token'] ?? data['access_token'])?.toString();
    if (token != null && token.isNotEmpty) {
      await SecureStorage.saveToken(token);
    }

    final laravelUser = UserModel.fromJson(
      Map<String, dynamic>.from(data['user'] as Map),
    );
    _ref.read(authProvider.notifier).updateUser(laravelUser);

    final isNewUser = data['is_new_user'] == true;
    return GoogleSyncResult(user: laravelUser, isNewUser: isNewUser);
  }

  Future<void> signOut() async {
    try {
      if (!kIsWeb && _googleSignIn != null) {
        await _googleSignIn!.signOut();
      }
      final supabase = Supabase.instance.client;
      await supabase.auth.signOut();
      await SecureStorage.deleteToken();
      _ref.read(authProvider.notifier).clearSession();
    } catch (e) {
      throw Exception('Gagal logout: $e');
    }
  }

  bool get isSignedIn => !kIsWeb
      ? (_googleSignIn?.currentUser != null)
      : (Supabase.instance.client.auth.currentSession != null);
}
