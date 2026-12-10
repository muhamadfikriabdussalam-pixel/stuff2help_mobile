import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../auth/providers/auth_provider.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../models/voucher_model.dart';
import '../repositories/voucher_repository.dart';
import '../services/voucher_service.dart';
import 'penukaran_provider.dart';

final voucherRepositoryProvider = Provider<VoucherRepository>((ref) {
  return VoucherRepository(VoucherService());
});

final voucherListProvider = FutureProvider<List<VoucherModel>>((ref) async {
  final repo = ref.read(voucherRepositoryProvider);
  return await repo.getVouchers();
});

final voucherActionProvider = Provider<VoucherActionNotifier>((ref) {
  return VoucherActionNotifier(ref);
});

class VoucherActionNotifier {
  final Ref ref;
  VoucherActionNotifier(this.ref);

  // Admin: create voucher
  Future<VoucherModel> createVoucher(Map<String, dynamic> data) async {
    final repo = ref.read(voucherRepositoryProvider);
    final result = await repo.createVoucher(data);
    ref.invalidate(voucherListProvider);
    return result;
  }

  // Admin: update voucher
  Future<VoucherModel> updateVoucher(int id, Map<String, dynamic> data) async {
    final repo = ref.read(voucherRepositoryProvider);
    final result = await repo.updateVoucher(id, data);
    ref.invalidate(voucherListProvider);
    return result;
  }

  // Admin: delete voucher
  Future<void> deleteVoucher(int id) async {
    final repo = ref.read(voucherRepositoryProvider);
    await repo.deleteVoucher(id);
    ref.invalidate(voucherListProvider);
  }

  // Donatur: redeem voucher
  Future<Map<String, dynamic>> redeemVoucher(int voucherId) async {
    final repo = ref.read(voucherRepositoryProvider);
    final result = await repo.redeemVoucher(voucherId);
    ref.invalidate(voucherListProvider);
    ref.invalidate(penukaranListProvider);
    ref.invalidate(donaturDashboardProvider);
    await ref.read(authProvider.notifier).refreshProfile();
    return result;
  }
}
