import '../../../core/utils/pagination_helper.dart';
import '../models/penukaran_poin_model.dart';

class PenukaranService {
  Future<List<PenukaranPoinModel>> getPenukaran() async {
    final data = await PaginationHelper.fetchAll('/penukaran-poin');
    return data
        .map((e) => PenukaranPoinModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }
}
