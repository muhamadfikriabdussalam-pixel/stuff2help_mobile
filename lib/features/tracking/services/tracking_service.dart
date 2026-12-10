import '../../../core/network/dio_client.dart';
import '../../../core/utils/pagination_helper.dart';
import '../models/driver_distribusi_model.dart';
import '../models/tracking_model.dart';

class TrackingService {
  Future<List<DriverDistribusi>> getDriverDistribusi() async {
    final data = await PaginationHelper.fetchAll('/distribusi');
    return data
        .map((e) => DriverDistribusi.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<Map<String, dynamic>> startPickup(Map<String, dynamic> data) async {
    final response = await DioClient.dio.post(
      '/tracking/start-pickup',
      data: data,
    );
    return response.data;
  }

  Future<Map<String, dynamic>> startDelivery(Map<String, dynamic> data) async {
    final response = await DioClient.dio.post(
      '/tracking/start-delivery',
      data: data,
    );
    return response.data;
  }

  Future<Map<String, dynamic>> updateLocation(Map<String, dynamic> data) async {
    final response = await DioClient.dio.post(
      '/tracking/update-location',
      data: data,
    );
    return response.data;
  }

  Future<List<TrackingModel>> getTrackingHistory(int distribusiId) async {
    final response = await DioClient.dio.get(
      '/tracking/distribusi/$distribusiId',
    );
    final List data = response.data['data'];
    return data.map((e) => TrackingModel.fromJson(e)).toList();
  }
}
