import '../network/dio_client.dart';

class PaginationHelper {
  /// Fetches all pages from a Laravel paginated endpoint returning `{ data: { data: [...], last_page: N } }`
  /// or a plain list `{ data: [...] }`.
  static Future<List<dynamic>> fetchAll(
    String path, {
    Map<String, dynamic>? queryParameters,
    int perPage = 50,
  }) async {
    final baseParams = <String, dynamic>{
      ...?queryParameters,
      'per_page': perPage,
      'page': 1,
    };

    final firstResponse = await DioClient.dio.get(
      path,
      queryParameters: baseParams,
    );
    final firstPayload = firstResponse.data['data'];

    if (firstPayload is List) {
      return List<dynamic>.from(firstPayload);
    }

    if (firstPayload is! Map<String, dynamic>) {
      return [];
    }

    final results = List<dynamic>.from(firstPayload['data'] as List? ?? []);
    final int lastPage =
        (firstPayload['last_page'] as num?)?.toInt() ?? 1;

    for (var page = 2; page <= lastPage; page++) {
      final nextResponse = await DioClient.dio.get(
        path,
        queryParameters: {...baseParams, 'page': page},
      );
      final nextPayload = nextResponse.data['data'];
      if (nextPayload is Map && nextPayload['data'] is List) {
        results.addAll(nextPayload['data'] as List);
      }
    }

    return results;
  }
}
