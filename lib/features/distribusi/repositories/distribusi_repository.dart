import '../models/distribusi_model.dart';
import '../services/distribusi_service.dart';

class DistribusiRepository {
  final DistribusiService service;
  DistribusiRepository(this.service);

  Future<List<DistribusiModel>> getDistribusi() => service.getDistribusi();
  Future<DistribusiModel> getDistribusiDetail(int id) =>
      service.getDistribusiDetail(id);
  Future<void> createDistribusi(Map<String, dynamic> data) =>
      service.createDistribusi(data);
  Future<void> updateDistribusi(int id, Map<String, dynamic> data) =>
      service.updateDistribusi(id, data);
  Future<void> deleteDistribusi(int id) => service.deleteDistribusi(id);

  // ✅ Tambahan untuk dropdown (arsitektur konsisten)
  Future<List<Map<String, dynamic>>> getAvailableMatchings() =>
      service.getAvailableMatchings();
  Future<List<Map<String, dynamic>>> getDrivers() => service.getDrivers();
}
