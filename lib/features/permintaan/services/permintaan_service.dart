import 'package:dio/dio.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/utils/pagination_helper.dart';
import '../models/permintaan_model.dart';

class PermintaanService {
  Future<List<PermintaanModel>> getPermintaan() async {
    final data = await PaginationHelper.fetchAll(
      '/permintaan-barang',
      queryParameters: {'status': 'Semua'},
    );
    return data
        .map((e) => PermintaanModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<PermintaanModel> getDetail(int id) async {
    final response = await DioClient.dio.get('/permintaan-barang/$id');
    return PermintaanModel.fromJson(response.data['data']);
  }

  Future<Response> createPermintaan(Map<String, dynamic> data) async {
    return await DioClient.dio.post('/permintaan-barang', data: data);
  }

  Future<Response> updatePermintaan(int id, Map<String, dynamic> data) async {
    return await DioClient.dio.put('/permintaan-barang/$id', data: data);
  }

  Future<Response> deletePermintaan(int id) async {
    return await DioClient.dio.delete('/permintaan-barang/$id');
  }
}
