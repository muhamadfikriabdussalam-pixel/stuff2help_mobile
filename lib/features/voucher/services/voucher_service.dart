import '../../../core/network/dio_client.dart';
import '../../../core/utils/pagination_helper.dart';
import '../models/voucher_model.dart';

class VoucherService {
  // GET /voucher (public/aktif atau admin semua)
  Future<List<VoucherModel>> getVouchers() async {
    final list = await PaginationHelper.fetchAll('/voucher');
    return list
        .map((e) => VoucherModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<VoucherModel> getVoucherDetail(int id) async {
    final response = await DioClient.dio.get('/voucher/$id');
    return VoucherModel.fromJson(response.data['data']);
  }

  // CREATE (Admin)
  Future<VoucherModel> createVoucher(Map<String, dynamic> data) async {
    final response = await DioClient.dio.post('/voucher', data: data);
    return VoucherModel.fromJson(response.data['data']);
  }

  // UPDATE (Admin)
  Future<VoucherModel> updateVoucher(int id, Map<String, dynamic> data) async {
    final response = await DioClient.dio.put('/voucher/$id', data: data);
    return VoucherModel.fromJson(response.data['data']);
  }

  // DELETE (Admin)
  Future<void> deleteVoucher(int id) async {
    await DioClient.dio.delete('/voucher/$id');
  }

  // REDEEM (Donatur)
  Future<Map<String, dynamic>> redeemVoucher(int voucherId) async {
    final response = await DioClient.dio.post(
      '/voucher/redeem',
      data: {'voucher_id': voucherId},
    );
    return response.data;
  }
}
