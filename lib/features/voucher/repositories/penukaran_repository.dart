import '../models/penukaran_poin_model.dart';
import '../services/penukaran_service.dart';

class PenukaranRepository {
  final PenukaranService service;
  PenukaranRepository(this.service);

  Future<List<PenukaranPoinModel>> getPenukaran() => service.getPenukaran();
}
