import '../models/rating_model.dart';
import '../services/rating_service.dart';

class RatingRepository {
  final RatingService service;
  RatingRepository(this.service);

  Future<RatingModel> submitRating(Map<String, dynamic> data) =>
      service.submitRating(data);

  Future<RatingModel> getRatingByDistribusi(int distribusiId) =>
      service.getRatingByDistribusi(distribusiId);
}
