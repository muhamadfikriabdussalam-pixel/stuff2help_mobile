// lib/core/config/google_config.dart
// Konfigurasi Client ID untuk Google Sign-In dan Supabase OAuth

class GoogleConfig {
  // Web Client ID – digunakan untuk Supabase Google OAuth
  // (Authorized redirect URI: https://[PROJECT_REF].supabase.co/auth/v1/callback)
  static const String webClientId =
      '758158002094-avpd97435co0c2pafeo8444qimp9c275.apps.googleusercontent.com';

  // iOS Client ID – digunakan untuk Google Sign-In di perangkat iOS
  // (Bundle ID: com.example.stuff2help_mobile)
  static const String iosClientId =
      '758158002094-06forssr382ntmt83phim32kpg37h3l3.apps.googleusercontent.com';

  // Android Client ID – hanya untuk dokumentasi, karena
  // akan otomatis terbaca dari google-services.json di project Android
  // (Package name: com.example.stuff2help_mobile)
  static const String androidClientId =
      '758158002094-6vdj8as7ovidctduse6okegb2kp0ucds.apps.googleusercontent.com';
}
