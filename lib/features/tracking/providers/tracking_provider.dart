import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/driver_distribusi_model.dart';
import '../models/tracking_model.dart';
import '../repositories/tracking_repository.dart';
import '../services/tracking_service.dart';

final trackingRepositoryProvider = Provider<TrackingRepository>((ref) {
  return TrackingRepository(TrackingService());
});

// List distribusi driver
final driverDistribusiProvider = FutureProvider<List<DriverDistribusi>>((
  ref,
) async {
  final repo = ref.read(trackingRepositoryProvider);
  return await repo.getDriverDistribusi();
});

// Tracking history
final trackingHistoryProvider = FutureProvider.family<List<TrackingModel>, int>(
  (ref, distribusiId) async {
    final repo = ref.read(trackingRepositoryProvider);
    return await repo.getTrackingHistory(distribusiId);
  },
);

// Action provider untuk tracking
final trackingActionProvider = Provider<TrackingActionNotifier>((ref) {
  return TrackingActionNotifier(ref);
});

class TrackingActionNotifier {
  final Ref ref;
  TrackingActionNotifier(this.ref);

  Future<Map<String, dynamic>> startPickup(Map<String, dynamic> data) async {
    final repo = ref.read(trackingRepositoryProvider);
    final result = await repo.startPickup(data);
    // Refresh list setelah action
    ref.invalidate(driverDistribusiProvider);
    return result;
  }

  Future<Map<String, dynamic>> startDelivery(Map<String, dynamic> data) async {
    final repo = ref.read(trackingRepositoryProvider);
    final result = await repo.startDelivery(data);
    ref.invalidate(driverDistribusiProvider);
    return result;
  }

  Future<Map<String, dynamic>> updateLocation(Map<String, dynamic> data) async {
    final repo = ref.read(trackingRepositoryProvider);
    final result = await repo.updateLocation(data);
    return result;
  }
}
