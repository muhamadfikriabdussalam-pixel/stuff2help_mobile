import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/penukaran_poin_model.dart';
import '../repositories/penukaran_repository.dart';
import '../services/penukaran_service.dart';

final penukaranRepositoryProvider = Provider<PenukaranRepository>((ref) {
  return PenukaranRepository(PenukaranService());
});

final penukaranListProvider = FutureProvider<List<PenukaranPoinModel>>((
  ref,
) async {
  final repo = ref.read(penukaranRepositoryProvider);
  return await repo.getPenukaran();
});
