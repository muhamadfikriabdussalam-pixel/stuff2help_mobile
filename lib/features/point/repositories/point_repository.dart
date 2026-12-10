import '../models/riwayat_poin_model.dart';
import '../services/point_service.dart';

class PointRepository {
  final PointService service;
  PointRepository(this.service);

  Future<List<RiwayatPoinModel>> getRiwayatPoin() => service.getRiwayatPoin();
  Future<RiwayatPoinModel> getRiwayatPoinDetail(int id) =>
      service.getRiwayatPoinDetail(id);
}
