import '../../../core/network/dio_client.dart';
import '../../../core/utils/pagination_helper.dart';
import '../models/matching_model.dart';

class MatchingService {
  Future<List<MatchingModel>> getMatching() async {
    final data = await PaginationHelper.fetchAll('/matching');
    return data
        .map((e) => MatchingModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<MatchingModel> getMatchingDetail(int id) async {
    final response = await DioClient.dio.get('/matching/$id');
    return MatchingModel.fromJson(response.data['data']);
  }

  Future<void> generateMatching() async {
    await DioClient.dio.post('/matching/generate');
  }

  Future<void> approveMatching(int id) async {
    await DioClient.dio.put('/matching/$id/approve');
  }

  Future<void> rejectMatching(int id) async {
    await DioClient.dio.put('/matching/$id/reject');
  }
}
