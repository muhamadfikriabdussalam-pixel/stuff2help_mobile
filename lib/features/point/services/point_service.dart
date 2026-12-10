import '../../../core/network/dio_client.dart';
import '../../../core/utils/pagination_helper.dart';
import '../models/riwayat_poin_model.dart';

class PointService {
  Future<List<RiwayatPoinModel>> getRiwayatPoin() async {
    final data = await PaginationHelper.fetchAll('/reward-points');
    return data
        .map((e) => RiwayatPoinModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<RiwayatPoinModel> getRiwayatPoinDetail(int id) async {
    final response = await DioClient.dio.get('/reward-points/$id');
    return RiwayatPoinModel.fromJson(response.data['data']);
  }
}
