import 'package:dio/dio.dart';
import '../../../core/network/dio_client.dart';
import '../models/rating_model.dart';

class RatingService {
  Future<RatingModel> submitRating(Map<String, dynamic> data) async {
    try {
      final response = await DioClient.dio.post('/rating-driver', data: data);
      return RatingModel.fromJson(response.data['data']);
    } on DioException catch (e) {
      // Tangkap error validasi 422 dan lempar ulang dengan pesan
      if (e.response?.statusCode == 422) {
        final errors =
            e.response?.data['errors'] ?? e.response?.data['message'];
        throw Exception('Validasi gagal: $errors');
      }
      rethrow;
    }
  }

  Future<RatingModel> getRatingByDistribusi(int distribusiId) async {
    final response = await DioClient.dio.get('/rating-driver/$distribusiId');
    return RatingModel.fromJson(response.data['data']);
  }
}
