import '../../../core/utils/pagination_helper.dart';
import '../../../models/barang_donasi_model.dart';
import 'barang_service.dart';

class BarangRepository {
  final BarangService service;

  BarangRepository(this.service);

  Future<List<BarangDonasi>> getBarang() async {
    final items = await PaginationHelper.fetchAll('/barang-donasi');
    return items
        .map((e) => BarangDonasi.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  // Method baru: getBarangWithFilter untuk filter bulan & tahun
  Future<List<BarangDonasi>> getBarangWithFilter({
    int? month,
    int? year,
  }) async {
    final query = <String, dynamic>{};
    if (month != null && year != null) {
      query['month'] = month;
      query['year'] = year;
    }
    final items = await PaginationHelper.fetchAll(
      '/barang-donasi',
      queryParameters: query,
    );
    return items
        .map((e) => BarangDonasi.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<BarangDonasi> getDetail(int id) async {
    final response = await service.getDetail(id);
    return BarangDonasi.fromJson(response.data['data']);
  }

  // ✅ Diubah menjadi dynamic agar bisa menerima Map maupun FormData
  Future<void> createBarang(dynamic data) async {
    await service.createBarang(data);
  }

  // ✅ Diubah menjadi dynamic agar aman saat update data multipart
  Future<void> updateBarang(int id, dynamic data) async {
    await service.updateBarang(id, data);
  }

  Future<void> deleteBarang(int id) async {
    await service.deleteBarang(id);
  }
}
