import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/riwayat_poin_model.dart';
import '../repositories/point_repository.dart';
import '../services/point_service.dart';

final pointRepositoryProvider = Provider<PointRepository>((ref) {
  return PointRepository(PointService());
});

final riwayatPoinProvider = FutureProvider<List<RiwayatPoinModel>>((ref) async {
  final repo = ref.read(pointRepositoryProvider);
  return await repo.getRiwayatPoin();
});
