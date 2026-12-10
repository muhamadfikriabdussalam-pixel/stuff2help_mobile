import '../models/matching_model.dart';
import '../services/matching_service.dart';

class MatchingRepository {
  final MatchingService service;

  MatchingRepository(this.service);

  Future<List<MatchingModel>> getMatching() => service.getMatching();
  Future<MatchingModel> getMatchingDetail(int id) =>
      service.getMatchingDetail(id);
  Future<void> generateMatching() => service.generateMatching();
  Future<void> approveMatching(int id) => service.approveMatching(id);
  Future<void> rejectMatching(int id) => service.rejectMatching(id);
}
