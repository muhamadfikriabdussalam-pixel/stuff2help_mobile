import '../constants/api_constants.dart';

class UrlHelper {
  static String get originBaseUrl {
    final base = ApiConstants.baseUrl.trim();
    if (base.isEmpty) return '';
    return base.replaceFirst(RegExp(r'/api/?$'), '');
  }

  static String? resolveImageUrl(String? raw) {
    if (raw == null) return null;
    var cleaned = raw.trim();
    if (cleaned.isEmpty || cleaned.toUpperCase() == 'NULL') return null;

    if (cleaned.contains('storage//storage/')) {
      cleaned = cleaned.replaceAll('storage//storage/', 'storage/');
    } else if (cleaned.contains('storage/storage/')) {
      cleaned = cleaned.replaceAll('storage/storage/', 'storage/');
    }

    if (cleaned.startsWith('http://') || cleaned.startsWith('https://')) {
      return cleaned;
    }

    final origin = originBaseUrl;
    if (origin.isEmpty) return cleaned;

    if (cleaned.startsWith('/')) {
      return '$origin$cleaned';
    }
    if (cleaned.startsWith('storage/')) {
      return '$origin/$cleaned';
    }
    return '$origin/storage/$cleaned';
  }
}
