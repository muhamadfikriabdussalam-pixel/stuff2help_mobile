import '../models/permintaan_model.dart';
import '../services/permintaan_service.dart';

class PermintaanRepository {
  final PermintaanService service;

  PermintaanRepository(this.service);

  Future<List<PermintaanModel>> getPermintaan() async {
    return await service.getPermintaan();
  }

  Future<PermintaanModel> getDetail(int id) async {
    return await service.getDetail(id);
  }

  Future<void> createPermintaan(Map<String, dynamic> data) async {
    await service.createPermintaan(data);
  }

  Future<void> updatePermintaan(int id, Map<String, dynamic> data) async {
    await service.updatePermintaan(id, data);
  }

  Future<void> deletePermintaan(int id) async {
    await service.deletePermintaan(id);
  }
}
