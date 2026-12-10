import '../../../core/network/dio_client.dart';
import '../../../core/utils/pagination_helper.dart';
import '../models/distribusi_model.dart';

class DistribusiService {
  Future<List<DistribusiModel>> getDistribusi() async {
    final data = await PaginationHelper.fetchAll('/distribusi');
    return data
        .map((e) => DistribusiModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<DistribusiModel> getDistribusiDetail(int id) async {
    final response = await DioClient.dio.get('/distribusi/$id');
    return DistribusiModel.fromJson(response.data['data']);
  }

  Future<void> createDistribusi(Map<String, dynamic> data) async {
    await DioClient.dio.post('/distribusi', data: data);
  }

  Future<void> updateDistribusi(int id, Map<String, dynamic> data) async {
    await DioClient.dio.put('/distribusi/$id', data: data);
  }

  Future<void> deleteDistribusi(int id) async {
    await DioClient.dio.delete('/distribusi/$id');
  }

  // ✅ Ambil daftar matching yang status 'Disetujui' dan belum memiliki distribusi
  //    Parameter excludeMatchingIds digunakan untuk filter manual jika diperlukan
  Future<List<Map<String, dynamic>>> getAvailableMatchings({
    List<int> excludeMatchingIds = const [],
  }) async {
    final data = await PaginationHelper.fetchAll(
      '/matching',
      queryParameters: {'status': 'Disetujui'},
    );

    return data
        .where(
          (item) =>
              item['status'] == 'Disetujui' &&
              !excludeMatchingIds.contains(item['id']),
        )
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
  }

  // ✅ Ambil daftar driver
  Future<List<Map<String, dynamic>>> getDrivers() async {
    final data = await PaginationHelper.fetchAll(
      '/users',
      queryParameters: {'role': 'Driver'},
    );
    return data.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }
}
