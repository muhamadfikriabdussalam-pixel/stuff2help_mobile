import '../models/driver_distribusi_model.dart';
import '../models/tracking_model.dart';
import '../services/tracking_service.dart';

class TrackingRepository {
  final TrackingService service;
  TrackingRepository(this.service);

  Future<List<DriverDistribusi>> getDriverDistribusi() =>
      service.getDriverDistribusi();

  Future<Map<String, dynamic>> startPickup(Map<String, dynamic> data) =>
      service.startPickup(data);

  Future<Map<String, dynamic>> startDelivery(Map<String, dynamic> data) =>
      service.startDelivery(data);

  Future<Map<String, dynamic>> updateLocation(Map<String, dynamic> data) =>
      service.updateLocation(data);

  Future<List<TrackingModel>> getTrackingHistory(int distribusiId) =>
      service.getTrackingHistory(distribusiId);
}
