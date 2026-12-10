import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/rating_model.dart';
import '../repositories/rating_repository.dart';
import '../services/rating_service.dart';
import '../../distribusi/providers/distribusi_provider.dart';

final ratingRepositoryProvider = Provider<RatingRepository>((ref) {
  return RatingRepository(RatingService());
});

final ratingByDistribusiProvider = FutureProvider.family<RatingModel?, int>((
  ref,
  distribusiId,
) async {
  try {
    final repo = ref.read(ratingRepositoryProvider);
    return await repo.getRatingByDistribusi(distribusiId);
  } catch (_) {
    return null;
  }
});

final ratingActionProvider = Provider<RatingActionNotifier>((ref) {
  return RatingActionNotifier(ref);
});

class RatingActionNotifier {
  final Ref ref;
  RatingActionNotifier(this.ref);

  Future<RatingModel> submitRating({
    required int distribusiId,
    required double rating, // ✅ pastikan double
    String? ulasan,
  }) async {
    final repo = ref.read(ratingRepositoryProvider);
    final data = <String, dynamic>{
      'distribusi_id': distribusiId,
      'rating': rating, // ✅ sudah double
    };
    if (ulasan != null && ulasan.isNotEmpty) {
      data['ulasan'] = ulasan;
    }
    final result = await repo.submitRating(data);
    ref.invalidate(distribusiDetailProvider(distribusiId));
    ref.invalidate(distribusiListProvider);
    return result;
  }
}
