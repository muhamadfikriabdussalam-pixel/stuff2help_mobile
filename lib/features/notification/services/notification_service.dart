import '../../../core/network/dio_client.dart';
import '../../../core/utils/pagination_helper.dart';
import '../models/notification_model.dart';

class NotificationService {
  Future<List<NotificationModel>> getNotifications() async {
    final data = await PaginationHelper.fetchAll('/notifications');
    return data
        .map((e) => NotificationModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<NotificationModel> markAsRead(int id) async {
    final response = await DioClient.dio.put('/notifications/$id/read');
    return NotificationModel.fromJson(response.data['data']);
  }

  Future<int> getUnreadCount() async {
    final data = await PaginationHelper.fetchAll('/notifications');
    return data
        .where((e) => e['dibaca'] == false || e['dibaca'] == 0)
        .length;
  }
}
