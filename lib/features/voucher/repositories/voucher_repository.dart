import '../models/voucher_model.dart';
import '../services/voucher_service.dart';

class VoucherRepository {
  final VoucherService service;
  VoucherRepository(this.service);

  Future<List<VoucherModel>> getVouchers() => service.getVouchers();
  Future<VoucherModel> getVoucherDetail(int id) => service.getVoucherDetail(id);

  // Admin CRUD
  Future<VoucherModel> createVoucher(Map<String, dynamic> data) =>
      service.createVoucher(data);
  Future<VoucherModel> updateVoucher(int id, Map<String, dynamic> data) =>
      service.updateVoucher(id, data);
  Future<void> deleteVoucher(int id) => service.deleteVoucher(id);

  // Donatur redeem
  Future<Map<String, dynamic>> redeemVoucher(int voucherId) =>
      service.redeemVoucher(voucherId);
}
